import json
import os
from pathlib import Path
import re
import sys

import pymysql


def exists(cursor, view, table, column, value):
    cursor.execute(
        f"SELECT 1 FROM information_schema.{view} "
        f"WHERE table_schema=DATABASE() AND table_name=%s AND {column}=%s LIMIT 1",
        (table, value),
    )
    return cursor.fetchone() is not None


def apply_schema(cursor, source):
    for name in ("schema.sql", "02-monitor.sql", "03-members.sql", "04-spring-session.sql"):
        lines = (source / name).read_text().splitlines()
        sql = "\n".join(line for line in lines if not line.lstrip().startswith("--"))
        for statement in (item.strip() for item in sql.split(";") if item.strip()):
            if statement.startswith("CREATE TABLE ") and not statement.startswith("CREATE TABLE IF NOT EXISTS "):
                statement = statement.replace("CREATE TABLE ", "CREATE TABLE IF NOT EXISTS ", 1)
            column = re.match(r"ALTER TABLE (\w+) ADD COLUMN (\w+) ", statement)
            if column and exists(cursor, "columns", column[1], "column_name", column[2]):
                continue
            index = re.match(r"CREATE (?:UNIQUE )?INDEX (\w+) ON (\w+) ", statement)
            if index and exists(cursor, "statistics", index[2], "index_name", index[1]):
                continue
            dropped = re.match(r"ALTER TABLE (\w+) DROP INDEX (\w+),", statement)
            if dropped and not exists(cursor, "statistics", dropped[1], "index_name", dropped[2]):
                if not exists(cursor, "statistics", dropped[1], "index_name", "uq_owner_external"):
                    raise RuntimeError("Missing expected schedules index")
                continue
            cursor.execute(statement)


def main():
    runtime = Path("/run/harupyo")
    master = json.loads(Path(sys.argv[1]).read_text())
    app = json.loads(Path(sys.argv[2]).read_text())
    host = os.environ["HARUPYO_DB_HOST"]
    port = int(os.environ["HARUPYO_DB_PORT"])
    database = os.environ["HARUPYO_DB_NAME"]
    if database != "schedule" or app["username"] != "harupyo_app":
        raise RuntimeError("Unexpected database identifiers")
    if not re.fullmatch(r"[A-Za-z0-9]{40}", app["password"]):
        raise RuntimeError("Unexpected application secret format")

    with pymysql.connect(
        host=host, port=port, database=database,
        user=master["username"], password=master["password"],
        ssl_ca="/opt/harupyo-rds-bundle.pem", ssl_verify_cert=True, ssl_verify_identity=True,
        autocommit=True, connect_timeout=8, read_timeout=150, write_timeout=30,
    ) as connection, connection.cursor() as cursor:
        cursor.execute("SELECT GET_LOCK('harupyo_schema', 120)")
        if cursor.fetchone()[0] != 1:
            raise RuntimeError("Schema lock unavailable")
        cursor.execute("CREATE TABLE IF NOT EXISTS harupyo_schema_revision (revision INT PRIMARY KEY)")
        cursor.execute("SELECT 1 FROM harupyo_schema_revision WHERE revision=1")
        if cursor.fetchone() is None:
            apply_schema(cursor, Path("/opt/harupyo/db/mysql"))
            cursor.execute("INSERT INTO harupyo_schema_revision (revision) VALUES (1)")
        cursor.execute(
            "CREATE USER IF NOT EXISTS %s@%s IDENTIFIED BY %s REQUIRE SSL",
            (app["username"], "%", app["password"]),
        )
        cursor.execute("GRANT SELECT, INSERT, UPDATE, DELETE ON schedule.* TO 'harupyo_app'@'%'")
        cursor.execute("SELECT RELEASE_LOCK('harupyo_schema')")

    path = runtime / "app.env.tmp"
    jdbc = f"jdbc:mysql://{host}:{port}/{database}?sslMode=REQUIRED&connectionTimeZone=Asia/Seoul"
    path.write_text(
        f"DB_USER={app['username']}\nDB_PASSWORD={app['password']}\nSPRING_DATASOURCE_URL={jdbc}\n"
    )
    path.chmod(0o600)
    path.replace(runtime / "app.env")
    print("HARUPYO_DB_READY schema=1")


try:
    main()
except (pymysql.MySQLError, OSError, RuntimeError, ValueError, KeyError) as exc:
    code = exc.args[0] if exc.args and isinstance(exc.args[0], int) else ""
    sys.exit(f"DB bootstrap failed: {type(exc).__name__} {code}")
