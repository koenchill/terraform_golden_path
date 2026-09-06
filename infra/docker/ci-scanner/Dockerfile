FROM debian:bookworm-slim

ARG TERRAFORM_VERSION=1.5.7
ARG CHECKOV_VERSION=3.2.344
ARG TRIVY_VERSION=0.57.1
ARG GITLEAKS_VERSION=8.24.3

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
      ca-certificates curl unzip python3 python3-pip git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" -o /tmp/terraform.zip \
    && unzip /tmp/terraform.zip -d /usr/local/bin \
    && rm /tmp/terraform.zip \
    && pip3 install --break-system-packages "checkov==${CHECKOV_VERSION}" \
    && curl -fsSL "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-64bit.tar.gz" | tar -xz -C /usr/local/bin trivy \
    && curl -fsSL "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_linux_x64.tar.gz" | tar -xz -C /usr/local/bin gitleaks

WORKDIR /src
ENTRYPOINT ["/bin/sh", "-c"]
CMD ["terraform -version && checkov --version && trivy --version && gitleaks version"]
