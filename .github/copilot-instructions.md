# Copilot instructions

## Build, test, lint commands
- Build: `mvn clean package` (produces `target/discharge-1.0-SNAPSHOT-jar-with-dependencies.jar`)
- Tests: `mvn test`
- Single test: `mvn -Dtest=ClassName test`

## High-level architecture
This is a small Java ETL CLI. `Main` configures Log4j, pulls the latest spreadsheet from S3, parses it, inserts a slice of rows into MySQL, then posts a summary to Slack and records that summary in the database.

- **S3 ingest**: `S3Provider` builds an AWS S3 client from session credentials, and `BaseDeDados` lists the `discharge-bucket` bucket and reads the first object as the source Excel file.
- **Parsing**: `Arquivo` uses Apache POI to read the first sheet, maps fixed column indexes into `Leitura` or `LeituraExcedente`, and normalizes dates from `dd/MM/yyyy HH:mm` to `yyyy-MM-dd HH:mm:ss`.
- **Persistence + notifications**: `DBConnectionProvider` creates a `JdbcTemplate` from `DB_URL/DB_USER/DB_PASSWORD`. `Arquivo.inserirLeiturasNoBanco` skips existing `dt` values, inserts up to 48 rows into `leitura`, counts excedentes, and `Mensagem` posts to Slack and inserts into `historico_mensagens`.

## Key conventions
- **Environment variables**: `DB_URL`, `DB_USER`, `DB_PASSWORD`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `TOKEN` (Slack bot token).
- **Excel schema is positional**: column indexes are hard-coded (0=date, 1=consumo, 2=potência reativa atrasada, 3=potência reativa adiantada, 4=emissão, 5=fator potência atrasado, 6=fator potência adiantado, 8=status semana, 9=dia da semana).
- **Threshold logic**: `LeituraExcedente` is used when `consumo > 100.00` or `emissao > 0.04`.
- **Database invariants**: `leitura.dt` is treated as the dedupe key; inserts are capped at 48 per run and use `fkempresa = 1`.
- **Slack channel is fixed**: `Mensagem` posts to channel ID `C080F659GG0`.
