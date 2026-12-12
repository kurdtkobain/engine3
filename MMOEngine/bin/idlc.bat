@echo off
java -XX:+TieredCompilation -XX:TieredStopAtLevel=1 -Xmx128M -classpath "%~dp0..\lib\idlc.jar" org.sr.idlc.compiler.Compiler %*
