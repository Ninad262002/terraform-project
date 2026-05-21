ingress_ports = [22, 80, 443]

subnet = {
    public_subnet = {
        cidr_block = "10.0.1.0/24"
        public = true
    }

    private_subnet = {
        cidr_block = "10.0.2.0/24"
        public = false
    }
}