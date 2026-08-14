@echo off
REM Weekly rebalance: build the portfolio, then publish it to Quantphemes.
REM Point Windows Task Scheduler at this file. Logs land in logs\run.log.

cd /d "%~dp0"
if not exist logs mkdir logs

REM --- credentials -----------------------------------------------------
REM Prefer setting these as Windows user environment variables (setx) so the
REM API key is not sitting in this file. Uncomment only as a last resort.
REM set QP_API_KEY=qc_live_...
REM
REM These are the Small-Cap portfolio's own ids. Do NOT point this at the $248k
REM NASDAQ-100 portfolio (d4ddf27b-...) or the two will overwrite each other's
REM targets.
set QP_PORTFOLIO_ID=9f1c8053-ab6a-4df7-8eae-b7fbb7c7df06
set QP_STRATEGY_ID=bd5fadf3-4f69-4b47-bbd6-3a952a2ffa33

echo. >> logs\run.log
echo ==== %DATE% %TIME% ==== >> logs\run.log

python portfolio_engine.py >> logs\run.log 2>&1
if errorlevel 1 (
    echo ENGINE FAILED - nothing published >> logs\run.log
    exit /b 1
)

python quantphemes_publish.py --verify >> logs\run.log 2>&1
if errorlevel 1 (
    echo PUBLISH FAILED - CSV written but targets not sent >> logs\run.log
    exit /b 1
)

echo OK >> logs\run.log
