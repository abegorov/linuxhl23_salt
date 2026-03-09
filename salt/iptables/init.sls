iptables-persistent:
  pkg.installed: []

netfilter-persistent:
  service.running:
  - enable: True
  - require:
    - pkg: iptables-persistent
  - watch:
    - file: /etc/iptables/rules.v4
    - file: /etc/iptables/rules.v6

/etc/iptables/rules.v4:
  file.managed:
  - source: salt://iptables/files/rules.v4
  - user: root
  - group: root
  - mode: '0644'

/etc/iptables/rules.v6:
  file.managed:
  - source: salt://iptables/files/rules.v6
  - user: root
  - group: root
  - mode: '0644'
