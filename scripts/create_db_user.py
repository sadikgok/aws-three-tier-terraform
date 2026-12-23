"""Create the MySQL user the application logs in as with an IAM token.

Run from the repository root, once per new database, while the tunnel printed by
`terraform output -raw db_tunnel_command` is open in another terminal.
Needs: pip install PyMySQL

The master password is read with your own AWS credentials and is never printed,
stored, or made available to the application server.
"""
import json
import re
import ssl
import subprocess

import pymysql

TUNNEL_PORT = 3307


def run(*command):
    return subprocess.run(command, check=True, stdout=subprocess.PIPE, text=True).stdout


outputs = {k: v["value"] for k, v in json.loads(run("terraform", "output", "-json")).items()}
user, database = outputs["db_app_username"], outputs["db_name"]
for name in (user, database):
    if not re.fullmatch(r"\w+", name):
        raise SystemExit(f"Unexpected name: {name!r}")

secret = json.loads(run(
    "aws", "secretsmanager", "get-secret-value",
    "--region", outputs["aws_region"],
    "--secret-id", outputs["db_master_secret_arn"],
    "--query", "SecretString", "--output", "text",
))

# The certificate is still verified against the RDS CA. Only the hostname check
# is off, because through the tunnel the host is "127.0.0.1".
tls = ssl.create_default_context(cafile="global-bundle.pem")
tls.check_hostname = False

connection = pymysql.connect(
    host="127.0.0.1", port=TUNNEL_PORT, ssl=tls,
    user=secret["username"], password=secret["password"],
)
with connection, connection.cursor() as cursor:
    cursor.execute(
        f"CREATE USER IF NOT EXISTS '{user}'@'%' "
        "IDENTIFIED WITH AWSAuthenticationPlugin AS 'RDS' REQUIRE SSL"
    )
    cursor.execute(f"GRANT SELECT, INSERT, UPDATE, DELETE ON `{database}`.* TO '{user}'@'%'")

print(f"User '{user}' is ready on database '{database}'.")
