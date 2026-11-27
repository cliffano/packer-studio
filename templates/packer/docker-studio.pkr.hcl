packer {
  required_plugins {
    docker = {
      version = ">= 1.1.4"
      source  = "github.com/hashicorp/docker"
    }
    ansible = {
      version = ">= 1.1.6"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "version" {
  type    = string
  default = "x.x.x"
}

variable "arch" {
  type    = string
  default = "amd64"
}

locals {
  env_path = "/root/.cargo/bin:/root/.local/bin:/root/go/bin:.venv/bin:/opt/poetry-venv/bin:/opt/poetry/bin:/usr/local/go/bin:/usr/local/maven/bin:/usr/local/node/bin:/usr/local/openjdk-jdk/bin:/var/homebrew/linked/cyclonedx-cli/bin/:/home/linuxbrew/.linuxbrew/bin:/usr/local/bin:/usr/local/sbin:/usr/bin:/usr/sbin:/bin:/sbin"
}

source "docker" "studio" {
  image    = "cliffano/base:2.0.0"
  platform = "linux/${var.arch}"
  commit   = true
  run_command = [
    "-d",
    "-i",
    "-t",
    "{{.Image}}",
    "/bin/bash",
  ]
  changes = [
    "ENV LANG en_US.UTF-8",
    "ENV PATH ${local.env_path}"
  ]
}

build {
  sources = [
    "source.docker.studio"
  ]

  name = "studio"

  provisioner "shell" {
    inline = [
      "mkdir -p /tmp"
    ]
  }

  provisioner "shell" {
    script = "provisioners/shell/info-pre.sh"
    environment_vars = [
      "ENV_PATH=${local.env_path}"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-go.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
    extra_arguments = [
      "--extra-vars",
      "\"env_path=${local.env_path}\""
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-java.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-javascript.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-python.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-ruby.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-rust.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "ansible-local" {
    playbook_file = "provisioners/ansible/studio-zig.yml"
    galaxy_file = "requirements.yml"
    role_paths = [
      "stage/ansible/roles"
    ]
    collection_paths = [
      "stage/ansible/collections"
    ]
  }

  provisioner "shell" {
    script = "provisioners/shell/info-post.sh"
    environment_vars = [
      "ENV_PATH=${local.env_path}"
    ]
  }

  provisioner "shell" {
    script = "provisioners/shell/clean-image.sh"
    environment_vars = [
      "ENV_PATH=${local.env_path}"
    ]
  }

  provisioner "shell-local" {
    script = "provisioners/shell/clean-runner.sh"
    environment_vars = [
      "ENV_PATH=${local.env_path}"
    ]
  }

  post-processor "docker-tag" {
    repository = "cliffano/studio"
    tags        = [
      "latest",
      "${var.version}-${var.arch}"
    ]
  }
}
