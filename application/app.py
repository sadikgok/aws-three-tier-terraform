
import os
import subprocess
import ssl
from datetime import datetime, timezone

import pymysql
from fastapi import FastAPI, HTTPException

app = FastAPI(
    title="Three Tier AWS Application",
    description="AWS Cloud and DevOps portfolio project",
    version="1.1.0"
)

DB_HOST = os.environ["DB_HOST"]
DB_NAME = os.environ.get("DB_NAME", "appdb")
DB_PORT = int(os.environ.get("DB_PORT", "3306"))
DB_USER = os.environ.get("DB_USER", "appuser")
AWS_REGION = os.environ.get("AWS_REGION", "eu-north-1")
RDS_CA_BUNDLE = os.environ.get(
    "RDS_CA_BUNDLE",
    "/opt/three-tier-app/global-bundle.pem"
)


def generate_iam_token():
    result = subprocess.run(
        [
            "aws", "rds", "generate-db-auth-token",
            "--hostname", DB_HOST,
            "--port", str(DB_PORT),
            "--region", AWS_REGION,
            "--username", DB_USER
        ],
        capture_output=True,
        text=True,
        check=True
    )
    return result.stdout.strip()


class RDSClearPasswordPlugin:
    def __init__(self, connection):
        self.password = connection.password

    def authenticate(self, packet):
        password = self.password

        if isinstance(password, str):
            password = password.encode("utf-8")

        return password + b"\0"


@app.get("/")
def root():
    return {
        "application": "three-tier-app",
        "message": "Application is running"
    }


@app.get("/health")
def health():
    return {
        "status": "healthy",
        "application": "three-tier-app",
        "timestamp": datetime.now(timezone.utc).isoformat()
    }


@app.get("/db-health")
def db_health():
    try:
        token = generate_iam_token()
        tls_context = ssl.create_default_context(cafile=RDS_CA_BUNDLE)

        connection = pymysql.connect(
            host=DB_HOST,
            port=DB_PORT,
            user=DB_USER,
            password=token,
            database=DB_NAME,
            ssl=tls_context,
            connect_timeout=5,
            read_timeout=5,
            write_timeout=5,
            auth_plugin_map={
                "mysql_clear_password": RDSClearPasswordPlugin
            }
        )

        try:
            with connection.cursor() as cursor:
                cursor.execute(
                    "SELECT CURRENT_USER(), DATABASE(), 1"
                )
                result = cursor.fetchone()

            return {
                "status": "healthy",
                "database": result[1],
                "user": result[0],
                "query_result": result[2],
                "authentication": "IAM",
                "tls": "verified"
            }
        finally:
            connection.close()

    except Exception:
        raise HTTPException(
            status_code=503,
            detail="Database connection failed"
        )
