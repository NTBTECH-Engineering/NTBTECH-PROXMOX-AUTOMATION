source "null" "validation" {
  communicator = "none"
}

build {
  name    = "ntbtech-validation"
  sources = ["source.null.validation"]

  provisioner "shell-local" {
    inline = [
      "echo NTBTECH-PACKER-VALIDATION-SUCCESSFUL",
      "hostname -f",
      "whoami"
    ]
  }
}
