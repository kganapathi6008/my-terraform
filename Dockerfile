# Setup build arguments
ARG AWS_CLI_VERSION=2.15.34
ARG TERRAFORM_VERSION=1.7.5
ARG DEBIAN_VERSION=bookworm-20240311-slim
ARG TARGETARCH=amd64

# Download Terraform binary
FROM debian:${DEBIAN_VERSION} as terraform
ARG TERRAFORM_VERSION
ARG TARGETARCH

RUN apt update && apt install --no-install-recommends -y \
    ca-certificates \
    curl \
    gnupg \
    unzip

WORKDIR /workspace

RUN curl --silent --show-error --fail --remote-name https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${TARGETARCH}.zip && \
    unzip -j terraform_${TERRAFORM_VERSION}_linux_${TARGETARCH}.zip

# Install AWS CLI version 2
FROM debian:${DEBIAN_VERSION} as aws-cli
ARG AWS_CLI_VERSION
RUN apt update && apt install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    unzip \
    git \
    jq

WORKDIR /workspace

RUN curl --show-error --fail --output "awscliv2.zip" --remote-name "https://awscli.amazonaws.com/awscli-exe-linux-x86_64-${AWS_CLI_VERSION}.zip" && \
    unzip -u awscliv2.zip && \
    ./aws/install --install-dir /usr/local/aws-cli --bin-dir /usr/local/bin

FROM debian:${DEBIAN_VERSION} as eksctl-build
ARG ARCH=amd64
ARG PLATFORM=Linux_$ARCH

RUN apt update && apt install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    unzip \
    jq

WORKDIR /tmp

RUN curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_${PLATFORM}.tar.gz" && \
    tar -xzf eksctl_${PLATFORM}.tar.gz -C /tmp && rm eksctl_${PLATFORM}.tar.gz && \
    mv /tmp/eksctl /usr/local/bin

# Build final image
FROM debian:${DEBIAN_VERSION} as build
RUN apt update && apt install -y --no-install-recommends \
    ca-certificates\
    git \
    jq \
    openssh-server \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

COPY --from=terraform /workspace/terraform /usr/local/bin/terraform
COPY --from=aws-cli /usr/local/bin/ /usr/local/bin/
COPY --from=aws-cli /usr/local/aws-cli /usr/local/aws-cli
COPY --from=eksctl-build /usr/local/bin/eksctl /usr/local/bin/eksctl

#RUN groupadd --gid 1001 nonroot \
#    # user needs a home folder to store aws credentials
#    && useradd --gid nonroot --create-home --uid 1001 nonroot \
#    && chown nonroot:nonroot /workspace
#
#USER nonroot

CMD ["bash"]
