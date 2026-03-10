# Salt: конфигурация для нескольких серверов

## Задание

1. Развернуть **Salt master**.
2. Установить **Salt minion на каждый сервер проекта**.
3. Настроить управление конфигурацией **nginx** и **iptables** через **Salt**.

## Реализация

Задание выполненено в **Yandex Cloud** с помощью **Terraform**.
Скрипт [main.tf](main.tf) поднимает четыре виртуальные машины, на которые с помощью **Cloud-init** устанавливаются и настраиваются **salt-master** и **salt-minion**. Шаблон конфигурации для **Cloud-init** находится в файле [cloud-config.tftpl](cloud-config.tftpl).
**Salt** настраивается на автоматическое принятие всех ключей и выполнение **state.highstate** раз в минуту.
Конфигурации для **salt** находятся в директории [salt](salt) и копируются на **Salt master** в `/srv/salt` с помощью **terraform file provisioner**. Конфигурация **nginx** находится в директории [salt/nginx](salt/nginx), а конфигурация **iptables** находится в директории [salt/iptables](salt/iptables). Конфигурация **nginx** выводит список **grains** для узла на 80 порту, а конфигруация для **iptables** закрывает все порты, кроме **ssh** и **http**.

Для удобства отладки с помощью шаблона [ssh.tftpl](ssh.tftpl) создаются скрипты для подключения к поднятым виртуальным машинам:

- [ssh/salt-master-01](ssh/salt-master-01)
- [ssh/salt-nginx-01](ssh/salt-nginx-01)
- [ssh/salt-nginx-02](ssh/salt-nginx-02)
- [ssh/salt-nginx-03](ssh/salt-nginx-03)

С помощью шаблона [provision.tftpl](provision.tftpl) создаётся скрипт [provision.sh](provision.sh), который нужен для копирования директории [salt](salt) на **salt-master** (с помощью **rsync**). Скрипт [provision.sh](provision.sh) нужен исключительно для отладки, так как **file provisioner** уже делает это при развёртывании виртуальных машин.

## Запуск

1. Необходимо установить и настроить утилиту **yc** по инструкции [Начало работы с интерфейсом командной строки](https://yandex.cloud/ru/docs/cli/quickstart).
2. Необходимо установить **Terraform** по инструкции [Начало работы с Terraform](https://yandex.cloud/ru/docs/tutorials/infrastructure-management/terraform-quickstart).
3. Необходимо установить **Ansible**.
4. Необходимо перейти в папку проекта и запустить скрипт [up.sh](up.sh).

## Проверка

Протестировано в **OpenSUSE Tumbleweed** с **Terraform 1.14.6**.

С помощью скрипта [ssh/salt-master-01](ssh/salt-master-01) подключимся к **salt-master-01** и проверим работу **salt**.

Проверим список принятых ключей:

```text
root@salt-master-01:~# salt-key -L
Accepted Keys:
salt-nginx-01.ru-central1.internal
salt-nginx-02.ru-central1.internal
salt-nginx-03.ru-central1.internal
Denied Keys:
Unaccepted Keys:
Rejected Keys:
```

Проверим состояние всех миньонов:

```text
root@salt-master-01:~# salt-run manage.status
down:
up:
    - salt-nginx-01.ru-central1.internal
    - salt-nginx-02.ru-central1.internal
    - salt-nginx-03.ru-central1.internal
```

Выполним ping:

```text
root@salt-master-01:~# salt '*' test.ping
salt-nginx-03.ru-central1.internal:
    True
salt-nginx-02.ru-central1.internal:
    True
salt-nginx-01.ru-central1.internal:
    True
```

Проверим применение конфигурации:

```text
root@salt-master-01:~# salt '*' state.apply test=True
salt-nginx-02.ru-central1.internal:
----------
          ID: nginx
    Function: pkg.installed
      Result: True
     Comment: All specified packages are already installed
     Started: 16:31:47.984079
    Duration: 30.269 ms
     Changes:
----------
          ID: /etc/nginx
    Function: file.recurse
      Result: True
     Comment: The directory /etc/nginx is in the correct state
     Started: 16:31:48.016934
    Duration: 21.163 ms
     Changes:
----------
          ID: nginx
    Function: service.running
      Result: True
     Comment: The service nginx is already running
     Started: 16:31:48.038309
    Duration: 31.368 ms
     Changes:
----------
          ID: /var/www/html
    Function: file.recurse
      Result: True
     Comment: The directory /var/www/html is in the correct state
     Started: 16:31:48.069849
    Duration: 37.426 ms
     Changes:
----------
          ID: iptables-persistent
    Function: pkg.installed
      Result: True
     Comment: All specified packages are already installed
     Started: 16:31:48.107381
    Duration: 8.202 ms
     Changes:
----------
          ID: /etc/iptables/rules.v4
    Function: file.managed
      Result: True
     Comment: The file /etc/iptables/rules.v4 is in the correct state
     Started: 16:31:48.116227
    Duration: 4.413 ms
     Changes:
----------
          ID: /etc/iptables/rules.v6
    Function: file.managed
      Result: True
     Comment: The file /etc/iptables/rules.v6 is in the correct state
     Started: 16:31:48.120711
    Duration: 4.285 ms
     Changes:
----------
          ID: netfilter-persistent
    Function: service.running
      Result: True
     Comment: The service netfilter-persistent is already running
     Started: 16:31:48.125177
    Duration: 28.51 ms
     Changes:

Summary for salt-nginx-02.ru-central1.internal
------------
Succeeded: 8
Failed:    0
------------
Total states run:     8
Total run time: 165.636 ms
salt-nginx-01.ru-central1.internal:
----------
          ID: nginx
    Function: pkg.installed
      Result: True
     Comment: All specified packages are already installed
     Started: 16:31:47.986731
    Duration: 29.096 ms
     Changes:
----------
          ID: /etc/nginx
    Function: file.recurse
      Result: True
     Comment: The directory /etc/nginx is in the correct state
     Started: 16:31:48.018304
    Duration: 24.954 ms
     Changes:
----------
          ID: nginx
    Function: service.running
      Result: True
     Comment: The service nginx is already running
     Started: 16:31:48.043417
    Duration: 31.38 ms
     Changes:
----------
          ID: /var/www/html
    Function: file.recurse
      Result: True
     Comment: The directory /var/www/html is in the correct state
     Started: 16:31:48.074981
    Duration: 37.312 ms
     Changes:
----------
          ID: iptables-persistent
    Function: pkg.installed
      Result: True
     Comment: All specified packages are already installed
     Started: 16:31:48.112398
    Duration: 10.053 ms
     Changes:
----------
          ID: /etc/iptables/rules.v4
    Function: file.managed
      Result: True
     Comment: The file /etc/iptables/rules.v4 is in the correct state
     Started: 16:31:48.123527
    Duration: 5.905 ms
     Changes:
----------
          ID: /etc/iptables/rules.v6
    Function: file.managed
      Result: True
     Comment: The file /etc/iptables/rules.v6 is in the correct state
     Started: 16:31:48.129507
    Duration: 4.628 ms
     Changes:
----------
          ID: netfilter-persistent
    Function: service.running
      Result: True
     Comment: The service netfilter-persistent is already running
     Started: 16:31:48.134324
    Duration: 28.213 ms
     Changes:

Summary for salt-nginx-01.ru-central1.internal
------------
Succeeded: 8
Failed:    0
------------
Total states run:     8
Total run time: 171.541 ms
salt-nginx-03.ru-central1.internal:
----------
          ID: nginx
    Function: pkg.installed
      Result: True
     Comment: All specified packages are already installed
     Started: 16:31:48.011671
    Duration: 30.773 ms
     Changes:
----------
          ID: /etc/nginx
    Function: file.recurse
      Result: True
     Comment: The directory /etc/nginx is in the correct state
     Started: 16:31:48.045039
    Duration: 24.553 ms
     Changes:
----------
          ID: nginx
    Function: service.running
      Result: True
     Comment: The service nginx is already running
     Started: 16:31:48.069803
    Duration: 38.585 ms
     Changes:
----------
          ID: /var/www/html
    Function: file.recurse
      Result: True
     Comment: The directory /var/www/html is in the correct state
     Started: 16:31:48.108576
    Duration: 36.361 ms
     Changes:
----------
          ID: iptables-persistent
    Function: pkg.installed
      Result: True
     Comment: All specified packages are already installed
     Started: 16:31:48.145046
    Duration: 8.683 ms
     Changes:
----------
          ID: /etc/iptables/rules.v4
    Function: file.managed
      Result: True
     Comment: The file /etc/iptables/rules.v4 is in the correct state
     Started: 16:31:48.154370
    Duration: 4.88 ms
     Changes:
----------
          ID: /etc/iptables/rules.v6
    Function: file.managed
      Result: True
     Comment: The file /etc/iptables/rules.v6 is in the correct state
     Started: 16:31:48.159335
    Duration: 4.129 ms
     Changes:
----------
          ID: netfilter-persistent
    Function: service.running
      Result: True
     Comment: The service netfilter-persistent is already running
     Started: 16:31:48.163630
    Duration: 28.25 ms
     Changes:

Summary for salt-nginx-03.ru-central1.internal
------------
Succeeded: 8
Failed:    0
------------
Total states run:     8
Total run time: 176.214 ms
```

Проверим конфигурацию **nginx**, зайдём на один из узлов **terraform output**:

![Minion Grains: salt-nginx-01.ru-central1.internal](images/grains.png)

Проверим применение настроек **iptables**:

```text
root@salt-master-01:~# salt '*' cmd.run 'iptables -vL'
salt-nginx-02.ru-central1.internal:
    Chain INPUT (policy DROP 427 packets, 28305 bytes)
     pkts bytes target     prot opt in     out     source               destination
      288 33184 ACCEPT     all  --  lo     any     anywhere             anywhere
     3364  757K ACCEPT     all  --  any    any     anywhere             anywhere             ctstate RELATED,ESTABLISHED
       10   520 DROP       all  --  any    any     anywhere             anywhere             ctstate INVALID
       10   520 ACCEPT     tcp  --  any    any     anywhere             anywhere             tcp dpt:ssh ctstate NEW,ESTABLISHED
        0     0 ACCEPT     tcp  --  any    any     anywhere             anywhere             tcp dpt:http ctstate NEW,ESTABLISHED

    Chain FORWARD (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination

    Chain OUTPUT (policy ACCEPT 405 packets, 34759 bytes)
     pkts bytes target     prot opt in     out     source               destination
      288 33184 ACCEPT     all  --  any    lo      anywhere             anywhere
     3413 1008K ACCEPT     all  --  any    any     anywhere             anywhere             ctstate ESTABLISHED
salt-nginx-01.ru-central1.internal:
    Chain INPUT (policy DROP 412 packets, 27664 bytes)
     pkts bytes target     prot opt in     out     source               destination
      306 35258 ACCEPT     all  --  lo     any     anywhere             anywhere
     3552  788K ACCEPT     all  --  any    any     anywhere             anywhere             ctstate RELATED,ESTABLISHED
       10   520 DROP       all  --  any    any     anywhere             anywhere             ctstate INVALID
       10   512 ACCEPT     tcp  --  any    any     anywhere             anywhere             tcp dpt:ssh ctstate NEW,ESTABLISHED
        4   192 ACCEPT     tcp  --  any    any     anywhere             anywhere             tcp dpt:http ctstate NEW,ESTABLISHED

    Chain FORWARD (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination

    Chain OUTPUT (policy ACCEPT 429 packets, 36334 bytes)
     pkts bytes target     prot opt in     out     source               destination
      306 35258 ACCEPT     all  --  any    lo      anywhere             anywhere
     3625 1080K ACCEPT     all  --  any    any     anywhere             anywhere             ctstate ESTABLISHED
salt-nginx-03.ru-central1.internal:
    Chain INPUT (policy DROP 473 packets, 31143 bytes)
     pkts bytes target     prot opt in     out     source               destination
      298 34452 ACCEPT     all  --  lo     any     anywhere             anywhere
     3607 2594K ACCEPT     all  --  any    any     anywhere             anywhere             ctstate RELATED,ESTABLISHED
       11   564 DROP       all  --  any    any     anywhere             anywhere             ctstate INVALID
        6   332 ACCEPT     tcp  --  any    any     anywhere             anywhere             tcp dpt:ssh ctstate NEW,ESTABLISHED
        8   484 ACCEPT     tcp  --  any    any     anywhere             anywhere             tcp dpt:http ctstate NEW,ESTABLISHED

    Chain FORWARD (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination

    Chain OUTPUT (policy ACCEPT 410 packets, 35080 bytes)
     pkts bytes target     prot opt in     out     source               destination
      298 34452 ACCEPT     all  --  any    lo      anywhere             anywhere
     3638 1032K ACCEPT     all  --  any    any     anywhere             anywhere             ctstate ESTABLISHED
root@salt-master-01:~# salt '*' cmd.run 'ip6tables -vL'
salt-nginx-01.ru-central1.internal:
    Chain INPUT (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination
        0     0 ACCEPT     all  --  lo     any     anywhere             anywhere
        0     0 ACCEPT     all  --  any    any     anywhere             anywhere             ctstate RELATED,ESTABLISHED
        0     0 DROP       all  --  any    any     anywhere             anywhere             ctstate INVALID

    Chain FORWARD (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination

    Chain OUTPUT (policy ACCEPT 2 packets, 112 bytes)
     pkts bytes target     prot opt in     out     source               destination
        0     0 ACCEPT     all  --  any    lo      anywhere             anywhere
        0     0 ACCEPT     all  --  any    any     anywhere             anywhere             ctstate ESTABLISHED
salt-nginx-03.ru-central1.internal:
    Chain INPUT (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination
        2   140 ACCEPT     all  --  lo     any     anywhere             anywhere
        0     0 ACCEPT     all  --  any    any     anywhere             anywhere             ctstate RELATED,ESTABLISHED
        0     0 DROP       all  --  any    any     anywhere             anywhere             ctstate INVALID

    Chain FORWARD (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination

    Chain OUTPUT (policy ACCEPT 2 packets, 112 bytes)
     pkts bytes target     prot opt in     out     source               destination
        2   140 ACCEPT     all  --  any    lo      anywhere             anywhere
        0     0 ACCEPT     all  --  any    any     anywhere             anywhere             ctstate ESTABLISHED
salt-nginx-02.ru-central1.internal:
    Chain INPUT (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination
        0     0 ACCEPT     all  --  lo     any     anywhere             anywhere
        0     0 ACCEPT     all  --  any    any     anywhere             anywhere             ctstate RELATED,ESTABLISHED
        0     0 DROP       all  --  any    any     anywhere             anywhere             ctstate INVALID

    Chain FORWARD (policy DROP 0 packets, 0 bytes)
     pkts bytes target     prot opt in     out     source               destination

    Chain OUTPUT (policy ACCEPT 2 packets, 112 bytes)
     pkts bytes target     prot opt in     out     source               destination
        0     0 ACCEPT     all  --  any    lo      anywhere             anywhere
        0     0 ACCEPT     all  --  any    any     anywhere             anywhere             ctstate ESTABLISHED

```
