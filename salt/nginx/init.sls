nginx:
  pkg.installed: []
  service.running:
  - enable: True
  - reload: True
  - require:
    - pkg: nginx
  - watch:
    - file: /etc/nginx

/etc/nginx:
  file.recurse:
  - source: salt://nginx/files/conf
  - clean: False
  - user: root
  - group: root
  - dir_mode: '0755'
  - file_mode: '0644'
  - require:
    - pkg: nginx

/var/www/html:
  file.recurse:
  - source: salt://nginx/files/html
  - clean: True
  - user: root
  - group: root
  - dir_mode: '0755'
  - file_mode: '0644'
  - template: jinja
  - require:
    - pkg: nginx
