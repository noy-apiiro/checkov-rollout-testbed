resource "oci_objectstorage_bucket" "public" {
  compartment_id = "ocid1.compartment.oc1..example"
  name           = "public-oci-bucket"
  namespace      = "examplenamespace"
  access_type    = "ObjectRead"
  versioning     = "Disabled"
}

resource "oci_core_security_list" "wide_open" {
  compartment_id = "ocid1.compartment.oc1..example"
  vcn_id         = "ocid1.vcn.oc1..example"

  ingress_security_rules {
    protocol = "all"
    source   = "0.0.0.0/0"
  }

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }
}

resource "oci_core_instance" "no_disk_enc" {
  availability_domain = "AD-1"
  compartment_id      = "ocid1.compartment.oc1..example"
  shape               = "VM.Standard2.1"
  display_name        = "no-enc-instance"

  metadata = {
    user_data = base64encode("#!/bin/bash\necho admin:admin | chpasswd")
  }

  source_details {
    source_id   = "ocid1.image.oc1..example"
    source_type = "image"
  }

  is_pv_encryption_in_transit_enabled = false
}
