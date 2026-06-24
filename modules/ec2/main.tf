# Find the latest Amazon Linux 2023 AMI automatically
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ---------- Web tier security group: HTTP + HTTPS only ----------
resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "Allow HTTP and HTTPS inbound to the web tier"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

# ---------- App tier security group: reachable ONLY from the web tier ----------
resource "aws_security_group" "app" {
  name        = "${var.project_name}-app-sg"
  description = "Allow inbound only from the web tier security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "App traffic from web tier only"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-app-sg"
  }
}

# ---------- Web tier EC2 instance running Nginx ----------
resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = <<EOF
#!/bin/bash
dnf install -y nginx
systemctl enable nginx
systemctl start nginx
cat > /usr/share/nginx/html/index.html << 'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Student Registration</title>
  <style>
    body { font-family: 'Segoe UI', sans-serif; background:#f3f4f6; padding:40px; }
    .card { max-width:480px; margin:0 auto; background:#fff; padding:28px; border-radius:12px; box-shadow:0 1px 4px rgba(0,0,0,.1); }
    h1 { color:#1f2937; }
    label { display:block; margin-top:14px; font-weight:600; }
    input { width:100%; padding:10px; margin-top:6px; border:1px solid #d1d5db; border-radius:8px; box-sizing:border-box; }
    button { margin-top:20px; width:100%; padding:12px; background:#2563eb; color:#fff; border:none; border-radius:8px; font-size:16px; cursor:pointer; }
    .tier { text-align:center; color:#6b7280; margin-top:16px; font-size:13px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Student Registration</h1>
    <form action="/submit" method="post">
      <label>Full Name</label>
      <input type="text" name="name" required>
      <label>Email</label>
      <input type="email" name="email" required>
      <label>Course</label>
      <input type="text" name="course" required>
      <button type="submit">Register</button>
    </form>
    <p class="tier">Served by the Web Tier (Nginx) &middot; 3-Tier Architecture</p>
  </div>
</body>
</html>
HTML
EOF

  tags = {
    Name = "${var.project_name}-web"
  }
}

# ---------- App tier EC2 instance (private, no public IP) ----------
resource "aws_instance" "app" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = <<EOF
#!/bin/bash
echo "App tier backend placeholder: this is where submit.php / Flask would process form data and connect to RDS." > /home/ec2-user/app-info.txt
EOF

  tags = {
    Name = "${var.project_name}-app"
  }
}
