terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.7"
    }
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.191"
    }
  }
  required_version = "~> 1.14"
}
