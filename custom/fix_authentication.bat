@echo off
echo Manually integrating authentication system...

REM Copy custom MainWindow to override location
copy "res\CustomMainWindow.qml" "..\src\UI\MainWindow_backup.qml"
copy "res\CustomMainWindow.qml" "..\src\UI\MainWindow.qml"

REM Create AuthenticationScreens directory in main resources
mkdir "..\qml\AuthenticationScreens" 2>nul
copy "res\AuthenticationScreens\*" "..\qml\AuthenticationScreens\"

echo Authentication system integrated!
echo Now rebuild the project in Qt Creator
