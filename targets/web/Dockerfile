# TARGET 1 — Apache httpd 2.4.49, the version vulnerable to CVE-2021-41773.
# We enable CGI (mod_cgid) the way many real deployments did, and plant a
# flag OUTSIDE the web root, where only the traversal+RCE can read it.
FROM httpd:2.4.49

RUN sed -i \
      -e 's/^#LoadModule cgid_module/LoadModule cgid_module/' \
      -e 's/^#LoadModule cgi_module/LoadModule cgi_module/' \
      /usr/local/apache2/conf/httpd.conf \
 && printf '\nScriptAlias /cgi-bin/ "/usr/local/apache2/cgi-bin/"\n<Directory "/usr/local/apache2/cgi-bin">\n  AllowOverride None\n  Options +ExecCGI\n  Require all granted\n</Directory>\n' \
      >> /usr/local/apache2/conf/httpd.conf

RUN echo 'FLAG{apache-2-4-49-cve-2021-41773}' > /usr/local/apache2/conf/flag.txt \
 && chmod 644 /usr/local/apache2/conf/flag.txt \
 && echo '<h1>FakeCorp intranet — Apache 2.4.49</h1>' > /usr/local/apache2/htdocs/index.html
