# TODO store logs in /var/log
# TODO firewalld service
# TODO fix input/output handling in the systemd service, it is BROKEN currently (I think)

{% set version = 'v160.8' %}

/opt/mindustry/mindustry-{{ version }}.jar:
  file.managed:
    - source: https://github.com/Anuken/Mindustry/releases/download/{{ version }}/server-release.jar
    - source_hash: sha512=e643317ae9399882c58692d62fa4ec24db91f5780dc8f2ce266f337fee39d1d7186e7f186cbda27d63dfa9e14d57c9d30b9bdb57ecee73e033b0453d803c6b40
    - makedirs: True

/opt/mindustry/config:
  file.symlink:
    - target: /var/local/mindustry

/var/local/mindustry:
  file.directory:
    - user: mindustry
    - group: mindustry

mindustry:
  group.present:
    - system: True
  user.present:
    - home: /opt/mindustry
    - createhome: False
    - shell: /sbin/nologin
    - gid: mindustry
    - system: True
    - require:
      - group: mindustry
  # TODO this races with daemon-reload? I think?
  service.enabled:
    - require:
      - file: /etc/systemd/system/mindustry.service

/etc/systemd/system/mindustry.service:
  file.managed:
    - source: salt:///mindustry/mindustry.service
    - template: jinja
    - defaults:
      version: {{ version }}

# TODO run systemd-tmpfiles --create after this
/etc/tmpfiles.d/mindustry.conf:
  file.managed:
    - source: salt:///mindustry/tmpfiles.conf

mindustry-systemd-reload:
  cmd.run:
    - name: 'systemctl daemon-reload'
    - onchanges:
      - file: /etc/systemd/system/mindustry.service
