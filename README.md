# MISP Deployment (Codespaces setup)

This repository is a separate MISP deployment project. It does not modify the LIS Tech Hub Threat Intelligence Platform (TIP).

## Current phase: Codespaces development and validation

GitHub Codespaces is being used for initial installation and testing only. Codespaces can stop when idle and has usage limits, so it is **not** the final 24/7 production host.

MISP is started from the official [MISP Docker project](https://github.com/MISP/misp-docker), using its `feat/v3.0` branch in the Codespace. The upstream project requires Docker Engine 25+ and Docker Compose 2.17+.

## Prepare the local MISP environment

1. Open this repository in its GitHub Codespace.
2. Wait for the Dev Container setup to finish cloning the official MISP Docker project into `misp-docker/`.
3. In the Codespaces terminal, run:

   ```bash
   bash scripts/prepare-misp-codespace.sh
   ```

The script creates a private `misp-docker/.env` file with randomly generated administrator, MariaDB, and Redis passwords. It stores the administrator login details in `~/misp-admin-credentials.txt` with owner-only permissions. It validates the Compose configuration but does not start containers.

**Never commit or share** `.env`, `misp-admin-credentials.txt`, API keys, database dumps, or private keys. Do not paste passwords into chat.

## Next step after preparation

After the script reports successful validation, review its output and then start MISP from the terminal:

```bash
cd /workspaces/misp-deployment/misp-docker
docker compose pull
docker compose up -d
docker compose ps
```

The first startup can take several minutes while images are downloaded and services initialize. The web interface is expected on the forwarded Codespaces port 80. Keep the port visibility set to **Private**.

## Production hosting

Do not treat Codespaces as a permanent public 24/7 server. A separate persistent host, domain, TLS, backups, updates, and monitoring will be needed before public production launch. No Oracle Cloud or Render deployment is configured by this repository.
