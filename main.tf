data "yandex_compute_image" "ubuntu2404" {
  family = "ubuntu-2404-lts-oslogin"
}
resource "yandex_vpc_network" "default" {
  name = var.project
}
resource "yandex_vpc_subnet" "default" {
  name           = "${yandex_vpc_network.default.name}-${var.zone}"
  network_id     = yandex_vpc_network.default.id
  v4_cidr_blocks = ["10.130.0.0/24"]
}
resource "yandex_compute_instance" "master" {
  count       = 1
  name        = format("%s-%02d", "${var.project}-master", count.index + 1)
  hostname    = format("%s-%02d", "${var.project}-master", count.index + 1)
  platform_id = "standard-v3"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  scheduling_policy { preemptible = true }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu2404.id
      size     = 20
      type     = "network-ssd"
    }
  }
  network_interface {
    subnet_id = yandex_vpc_subnet.default.id
    ip_address = cidrhost(
      one(yandex_vpc_subnet.default.v4_cidr_blocks), 11 + count.index
    )
    nat       = true
  }
  metadata = {
    install-unified-agent = 0
    serial-port-enable    = 0
    user-data = templatefile("${path.module}/cloud-config.tftpl", {
      username   = var.ssh_username,
      public_key = file(format("%s.pub", var.ssh_key_file)),
      salt_version = var.salt_version,
      master = true,
      master_ips = []
    })
  }

  connection {
    type = "ssh"
    user = var.ssh_username
    host = self.network_interface.0.nat_ip_address
    private_key = file(var.ssh_key_file)
  }

  provisioner "remote-exec" {
    inline = [
      "sudo mkdir -p /srv/salt",
      "sudo chown ${var.ssh_username}:${var.ssh_username} /srv/salt"
     ]
  }
  provisioner "file" {
    source = "salt/"
    destination = "/srv/salt"
  }
}
resource "yandex_compute_instance" "nginx" {
  count       = 3
  name        = format("%s-%02d", "${var.project}-nginx", count.index + 1)
  hostname    = format("%s-%02d", "${var.project}-nginx", count.index + 1)
  platform_id = "standard-v3"
  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }
  scheduling_policy { preemptible = true }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu2404.id
      size     = 20
      type     = "network-ssd"
    }
  }
  network_interface {
    subnet_id = yandex_vpc_subnet.default.id
    ip_address = cidrhost(
      one(yandex_vpc_subnet.default.v4_cidr_blocks), 21 + count.index
    )
    nat       = true
  }
  metadata = {
    install-unified-agent = 0
    serial-port-enable    = 0
    user-data = templatefile("${path.module}/cloud-config.tftpl", {
      username   = var.ssh_username,
      public_key = file(format("%s.pub", var.ssh_key_file)),
      salt_version = var.salt_version,
      master = false,
      autosign = [],
      master_ips = [for inst in yandex_compute_instance.master :
        inst.network_interface.0.ip_address]
    })
  }
}
resource "local_file" "ssh" {
  for_each = {
    for h in concat(
      yandex_compute_instance.master,
      yandex_compute_instance.nginx,
    ) : h.name => h.network_interface.0.nat_ip_address
  }
  filename = "ssh/${each.key}"
  content = templatefile("${path.module}/ssh.tftpl", {
    username    = var.ssh_username,
    private_key = var.ssh_key_file,
    ip_address  = each.value
  })
  file_permission = "0755"
}
resource "local_file" "provision" {
  filename = "provision.sh"
  content = templatefile("${path.module}/provision.tftpl", {
    username    = var.ssh_username,
    private_key = var.ssh_key_file,
    ip_addresses  = [
      for h in concat(
        yandex_compute_instance.master
      ) : h.network_interface.0.nat_ip_address
    ]
  })
  file_permission = "0755"
}
