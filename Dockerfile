FROM httpd:latest

# copy site files into Apache web root
COPY . /usr/local/apache2/htdocs/
