: <<'@@@'
@echo off
setlocal

set "script_dir=%~dp0"

REM %~dp0 already ends with a trailing backslash
set "boot=%script_dir%.boot\boot.bat"
if not exist "%boot%" (
    >&2 echo '%boot%' does not exist!
    exit /B 1
)

REM WARNING: "%*" is fine for normal use,
REM but cmd.exe re-parsing can mangle arguments with tricky metacharacters.
call "%boot%" %*

REM /B exits the current batch script instead of CMD.EXE
exit /B %errorlevel%
@@@

# Polyglot launcher:
#   ./.boot/boot.bat under CMD.EXE
#   ./.boot/boot.sh under a POSIX shell

# See "Directory of the Script"
# at https://www.valvers.com/open-software/posix-shell-scripting/
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

# If boot.sh does not exist, the native `sh` error is good enough.
exec sh "$script_dir/.boot/boot.sh" "$@"

# Technical notes
#
# First, see "colon" under "14. Special Built-In Utilities"
# at https://pubs.opengroup.org/onlinepubs/9699919799/idx/shell.html
#
# ":" is the shell null command: it does nothing and succeeds.
#
# Next, see "2.7.4 Here-Document"
# at https://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html
#
# "<<" introduces a here-document for a command.
#
#   : <<'delimiter'
#       here-document
#   delimiter
#
# Quoting the delimiter suppresses expansion in the here-document body.
# The here-document begins after the next <newline>,
# and continues until a line containing exactly the delimiter.
#
# Thus,
#
#   : <<'@@@'
#       ...
#   @@@
#
# feeds "..." to `:`, where it is ignored.
# That is where we store the CMD.EXE branch.
#
# CMD.EXE tolerates lines starting with ":" as label-like constructs.
# Thus, the first line is effectively a no-op under CMD.EXE.
#
# The CMD.EXE branch must exit before reaching the end of the here-doc.
