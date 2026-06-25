data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_launch_template" "app" {
  name_prefix   = "${local.name_prefix}-lt"
  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  vpc_security_group_ids = [aws_security_group.ec2.id]

  user_data = base64encode(<<-EOF
              #!/bin/bash
              # Update packages and install Nginx
              dnf update -y
              dnf install -y nginx

              # We write the enterprise HTML page directly
              cat << 'HTML_EOF' > /usr/share/nginx/html/index.html
              <!DOCTYPE html>
              <html lang="en">
              <head>
                  <meta charset="UTF-8">
                  <meta name="viewport" content="width=device-width, initial-scale=1.0">
                  <title>Enterprise Digital Delivery Platform</title>
                  <style>
                      :root {
                          --bg-dark: #0f172a;
                          --text-main: #f8fafc;
                          --accent: #3b82f6;
                      }
                      body {
                          font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                          background-color: var(--bg-dark);
                          color: var(--text-main);
                          display: flex;
                          flex-direction: column;
                          align-items: center;
                          justify-content: center;
                          height: 100vh;
                          margin: 0;
                          text-align: center;
                      }
                      h1 { font-size: 3rem; margin-bottom: 1rem; color: var(--accent); }
                      p { font-size: 1.25rem; max-width: 600px; color: #94a3b8; }
                      .badge { background: #1e293b; padding: 10px 20px; border-radius: 8px; border: 1px solid #334155; margin-top: 2rem;}
                  </style>
              </head>
              <body>
                  <h1>Enterprise App Platform</h1>
                  <p>Secure, highly available, and scalable infrastructure powered by AWS EC2 and ALB.</p>
                  <div class="badge">Deployed via Terraform Autonomously</div>
              </body>
              </html>
              HTML_EOF

              # Start and enable Nginx
              systemctl start nginx
              systemctl enable nginx
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${local.name_prefix}-app-instance"
    }
  }
}

resource "aws_autoscaling_group" "app" {
  name                = "${local.name_prefix}-asg"
  vpc_zone_identifier = aws_subnet.public[*].id
  target_group_arns   = [aws_lb_target_group.main.arn]

  desired_capacity = 2
  min_size         = 1
  max_size         = 3

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${local.name_prefix}-app-instance"
    propagate_at_launch = true
  }
}
