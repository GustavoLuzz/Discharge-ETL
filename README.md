# Discharge ETL

Small Java ETL for metallurgy operations that downloads an Excel spreadsheet from S3, normalizes readings, inserts them into MySQL, and posts a daily summary to Slack.

## What this application does
It receives an Excel report with energy consumption data, cleans and normalizes the readings, and stores them in a MySQL database. That database is later consumed by a REST API to generate insights about energy usage and threshold exceedances for metallurgy companies.

## How it works
1. `Main` configures Log4j and starts the flow.
2. `BaseDeDados` + `S3Provider` list the `discharge-bucket` bucket and download the first object.
3. `Arquivo` parses the first sheet, maps fixed columns into `Leitura`/`LeituraExcedente`, and formats dates.
4. Up to 48 non-duplicate rows are inserted into `leitura`, then a summary is posted to Slack and saved in `historico_mensagens`.

## Quick start (Docker)
1. Create a `.env` file with your AWS and Slack credentials (and optional DB overrides):
```env
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
AWS_SESSION_TOKEN=your_session_token
TOKEN=your_slack_bot_token

# Optional overrides
MYSQL_DATABASE=discharge
MYSQL_USER=discharge
MYSQL_PASSWORD=discharge
MYSQL_ROOT_PASSWORD=root
```
2. Build and run the ETL once:
```bash
docker compose up --build
```
3. Re-run the ETL without rebuilding:
```bash
docker compose run --rm app
```

The MySQL schema is initialized from `docker/init.sql` when the database container is created.

## Run locally
```bash
mvn clean package
java -jar target/discharge-1.0-SNAPSHOT-jar-with-dependencies.jar
```

## Configuration (environment variables)
| Variable | Purpose |
| --- | --- |
| `DB_URL` | JDBC URL for MySQL (e.g., `jdbc:mysql://host:3306/discharge`) |
| `DB_USER` | Database username |
| `DB_PASSWORD` | Database password |
| `AWS_ACCESS_KEY_ID` | AWS access key |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key |
| `AWS_SESSION_TOKEN` | AWS session token |
| `TOKEN` | Slack bot token |

## Data assumptions
- Bucket name is fixed to `discharge-bucket` and region is `us-east-1`.
- The first object in the bucket is treated as the source file.
- The first sheet is read, starting at row index 1 (row 0 is assumed to be headers).
- `LeituraExcedente` is used when `consumo > 100.00` or `emissao > 0.04`.

Column mapping:
| Column | Field | Format |
| --- | --- | --- |
| 0 | date | `dd/MM/yyyy HH:mm` |
| 1 | consumo | numeric |
| 2 | potencia reativa atrasada | numeric |
| 3 | potencia reativa adiantada | numeric |
| 4 | emissao | numeric |
| 5 | fator potencia atrasado | numeric |
| 6 | fator potencia adiantado | numeric |
| 8 | status semana | string |
| 9 | dia da semana | string |

## Database expectations
The ETL inserts into:
- `leitura` with fields `dt, consumo, potencia_reativa_atrasada, potencia_reativa_adiantada, emissao, fator_potencia_atrasado, fator_potencia_adiantado, status_semana, dia_semana, fkempresa`.
- `historico_mensagens` with fields `mensagem, data_hora, fkEmpresa`.

`dt` is treated as a dedupe key, inserts are capped at 48 per run, and `fkempresa`/`fkEmpresa` is set to `1`.

## Tests
```bash
mvn test
```

Run a single test:
```bash
mvn -Dtest=ClassName test
```