# Base: Debian Bookworm (Stable)
FROM debian:bookworm

# Metadata
LABEL maintainer="alex25bboy@gmail.com"
LABEL description="Debian Stable para uso diario con herramientas básicas y repositorios actualizados."

# Configurar repositorios y actualizar sistema
RUN echo "deb http://deb.debian.org/debian/ bookworm main contrib non-free" > /etc/apt/sources.list && \
    echo "deb-src http://deb.debian.org/debian/ bookworm main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb http://security.debian.org/debian-security bookworm-security main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb-src http://security.debian.org/debian-security bookworm-security main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb http://deb.debian.org/debian/ bookworm-updates main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb-src http://deb.debian.org/debian/ bookworm-updates main contrib non-free" >> /etc/apt/sources.list && \
    apt-get update && apt-get upgrade -y && apt-get clean

# Instalar herramientas básicas
RUN apt-get update && apt-get install -y \
    sudo \
    curl \
    wget \
    git \
    nano \
    vim \
    bash-completion \
    htop \
    unzip \
    && apt-get clean

# Crear usuario “usuario” con sudo
RUN useradd -ms /bin/bash admin && echo "admin:admin" | chpasswd && adduser admin sudo

# Mantener el contenedor activo
CMD ["tail", "-f", "/dev/null"]
