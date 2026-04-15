@echo off
cd /d "%~dp0"

:loop
claude --model opus --effort max --dangerously-skip-permissions --strict-mcp-config --mcp-config .mcp-patrasche.json --dangerously-load-development-channels server:patrasche
echo [%date% %time%] Patrasche exited (code: %ERRORLEVEL%), restarting in 3s...
timeout /t 3 >nul
goto loop
