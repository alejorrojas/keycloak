# Use the official Keycloak image
FROM quay.io/keycloak/keycloak:23.0.6

# Copy realm configuration
COPY realm-config/ /opt/keycloak/data/import/

# Set working directory
WORKDIR /opt/keycloak

# Default start command (can be overridden by Railway's startCommand)
# The --import-realm flag will import realms from /opt/keycloak/data/import/
CMD ["start", "--import-realm", "--hostname-strict=false", "--hostname-strict-https=false", "--http-enabled=true", "--health-enabled=true"]

