#!/usr/bin/env bash
set -Eeuo pipefail
umask 022
export DEBIAN_FRONTEND=noninteractive

apt-get -q update
apt-get -q -o DPkg::Lock::Timeout=120 install -y ca-certificates curl docker.io docker-compose-v2 git python3-pymysql unzip
systemctl enable --now docker.service

if [[ ! -x /usr/local/bin/aws ]]; then
  aws_install=$(mktemp -d)
  curl --fail --silent --show-error --retry 5 "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
    -o "$aws_install/aws.zip"
  unzip -q "$aws_install/aws.zip" -d "$aws_install"
  "$aws_install/aws/install"
  rm -rf -- "$aws_install"
fi
curl --fail --silent --show-error --retry 5 \
  "https://truststore.pki.rds.amazonaws.com/${region}/${region}-bundle.pem" \
  -o /opt/harupyo-rds-bundle.pem

APP_DIR=/opt/harupyo
install -d -m 0755 "$APP_DIR"
if [[ ! -d "$APP_DIR/.git" ]]; then
  git init --quiet "$APP_DIR"
  git -C "$APP_DIR" remote add origin '${repository}'
fi
if [[ "$(git -C "$APP_DIR" rev-parse --verify HEAD 2>/dev/null || true)" != '${app_revision}' ]]; then
  git -C "$APP_DIR" fetch --quiet --depth=1 origin '${app_revision}'
  git -C "$APP_DIR" checkout --quiet --detach FETCH_HEAD
fi

install -d -m 0755 /opt/harupyo-runtime
printf '%s' '${bootstrap_db_base64}' | base64 -d > /opt/harupyo-runtime/bootstrap_db.py
cat > /opt/harupyo-runtime/prepare-db <<'PREPARE'
#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
export AWS_REGION='${region}'
export AWS_MAX_ATTEMPTS=7 AWS_RETRY_MODE=standard AWS_PAGER=""
export HARUPYO_DB_HOST='${database.host}'
export HARUPYO_DB_PORT='${database.port}'
export HARUPYO_DB_NAME='${database.name}'
runtime=/run/harupyo
scratch=$(mktemp -d "$runtime/db.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
/usr/local/bin/aws secretsmanager get-secret-value --secret-id '${database.master_secret_arn}' \
  --output text --query SecretString > "$scratch/master.json"
/usr/local/bin/aws secretsmanager get-secret-value --secret-id '${database.app_secret_arn}' \
  --output text --query SecretString > "$scratch/app.json"
/usr/bin/python3 /opt/harupyo-runtime/bootstrap_db.py "$scratch/master.json" "$scratch/app.json"
PREPARE
chmod 0755 /opt/harupyo-runtime/prepare-db

cat > "$APP_DIR/compose.day5.yml" <<'COMPOSE'
name: harupyo
services:
  was:
    build:
      context: .
      dockerfile: springboot-backend/Dockerfile
    environment:
      DB_USER: "$${DB_USER:?DB_USER is required}"
      DB_PASSWORD: "$${DB_PASSWORD:?DB_PASSWORD is required}"
      SPRING_DATASOURCE_URL: "$${SPRING_DATASOURCE_URL:?SPRING_DATASOURCE_URL is required}"
      SPRING_PROFILES_ACTIVE: "${profile}"
      COOKIE_SECURE: "false"
      TZ: Asia/Seoul
  web:
    build:
      context: .
      dockerfile: apache-backend/Dockerfile
    ports:
      - "${service_port}:80"
    depends_on:
      - was
COMPOSE

cat > /etc/systemd/system/harupyo.service <<'UNIT'
[Unit]
Description=Harupyo Docker Compose
Wants=network-online.target
Requires=docker.service
After=network-online.target docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
Restart=on-failure
RestartSec=15
RuntimeDirectory=harupyo
RuntimeDirectoryMode=0700
WorkingDirectory=/opt/harupyo
TimeoutStartSec=600
TimeoutStopSec=60
ExecStartPre=/opt/harupyo-runtime/prepare-db
ExecStart=/usr/bin/docker compose -f compose.day5.yml --env-file /run/harupyo/app.env up -d --build --wait --wait-timeout 180
ExecStop=/usr/bin/docker compose -f compose.day5.yml --env-file /run/harupyo/app.env stop

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now harupyo.service

SERVICE_PORT=${service_port}
curl --fail --silent --show-error --retry 25 --retry-all-errors --max-time 5 \
  "http://127.0.0.1:$${SERVICE_PORT}/api/health" > /dev/null
printf '%s\n' 'HARUPYO_DAY5_BOOT_OK health=200' > /dev/console
