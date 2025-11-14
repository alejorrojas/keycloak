# Railway Deployment Guide for Keycloak

This guide will help you deploy Keycloak to Railway.

## Prerequisites

- Railway CLI installed and authenticated
- Project linked to Railway (already done: `railway link`)

## Step 1: Add PostgreSQL Database Service

Railway needs a separate PostgreSQL service. Add it using:

```bash
railway add -d postgres
```

This will create a PostgreSQL database service and make the connection details available via environment variables.

## Step 2: Link to the Keycloak Service

Make sure you're linked to the Keycloak service:

```bash
railway service keycloak
```

## Step 3: Set Environment Variables

Set the required environment variables for Keycloak. You'll need to set these in Railway:

### Required Variables:

```bash
# Admin credentials (replace with your values)
railway variables --set KEYCLOAK_ADMIN=admin
railway variables --set KEYCLOAK_ADMIN_PASSWORD=ds2025

# Database configuration (use Railway's Postgres service)
railway variables --set KC_DB=postgres
railway variables --set KC_DB_URL="jdbc:postgresql://${{Postgres.PGHOST}}:${{Postgres.PGPORT}}/${{Postgres.PGDATABASE}}"
railway variables --set KC_DB_USERNAME="${{Postgres.PGUSER}}"
railway variables --set KC_DB_PASSWORD="${{Postgres.PGPASSWORD}}"

# Keycloak server configuration
railway variables --set KC_HTTP_ENABLED=true
railway variables --set KC_HOSTNAME_STRICT_HTTPS=false
railway variables --set KC_HOSTNAME_STRICT_BACKCHANNEL=false
railway variables --set KC_HEALTH_ENABLED=true

# Hostname configuration (Railway will provide the domain)
railway variables --set KC_HOSTNAME_PORT=8080
```

**Note:** Railway automatically provides a `PORT` environment variable. Keycloak will use port 8080 internally, but Railway will route traffic from its assigned port.

### Alternative: Set via Railway Dashboard

You can also set these variables via the Railway dashboard:
1. Go to your project on Railway
2. Select the `keycloak` service
3. Go to the "Variables" tab
4. Add each variable manually

## Step 4: Deploy

Deploy your application:

```bash
railway up
```

## Step 5: Access Keycloak

After deployment:
1. Railway will provide a public URL for your service
2. Access the Keycloak admin console at: `https://your-railway-url.railway.app`
3. Login with:
   - Username: `admin` (or your KEYCLOAK_ADMIN value)
   - Password: `ds2025` (or your KEYCLOAK_ADMIN_PASSWORD value)

## Important Notes

1. **Realm Import**: The realm configuration from `realm-config/ds-2025-realm.json` will be automatically imported on first startup due to the `--import-realm` flag in the start command.

2. **Database Connection**: Make sure the Postgres service is deployed and running before deploying Keycloak, as Keycloak needs the database to start.

3. **Port Configuration**: Railway assigns a dynamic port via the `PORT` environment variable. Keycloak runs on port 8080 internally, and Railway's proxy handles the routing.

4. **HTTPS**: Railway provides HTTPS automatically, so `KC_HOSTNAME_STRICT_HTTPS=false` allows Railway to handle SSL termination.

## Troubleshooting

### If deployment fails:

1. Check the build logs: `railway logs`
2. Verify all environment variables are set correctly
3. Ensure the Postgres service is running
4. Check that the realm-config directory is being copied correctly in the Dockerfile

### If Keycloak can't connect to the database:

1. Verify the Postgres service is running
2. Check that `KC_DB_URL`, `KC_DB_USERNAME`, and `KC_DB_PASSWORD` are set correctly
3. Ensure the Postgres service variables are accessible (they should be if you used `${{Postgres.*}}` syntax)

## Getting the Public URL

After deployment, get your service URL:

```bash
railway domain
```

Or check the Railway dashboard for the service URL.

