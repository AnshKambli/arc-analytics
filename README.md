# ARC Analytics Platform - Docker Deployment

This guide explains how to deploy the ARC Analytics Platform using Docker.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running.

## Quick Start

1.  **Stop any local instances**:
    If you have the app running locally via `node server.js` or a local MySQL server on port 3306, stop them to avoid port conflicts.

2.  **Build and Run**:
    Open a terminal in this directory and run:
    ```bash
    docker-compose up --build
    ```

3.  **Access the Application**:
    Open your browser and go to:
    [http://localhost:3000/login.html](http://localhost:3000/login.html)

## Default Credentials

The database is automatically initialized with the following accounts:

| Role | Username | Password |
| :--- | :--- | :--- |
| **CEO** | `ceo` | `ceo123` |
| **CFO** | `cfo` | `cfo123` |
| **VP Retail** | `vp2` | `vp2123` |
| **AVP** | `avp2` | `avp2123` |
| **Data Scientist** | `data_scientist` | `ds123` |
| **Upload Manager** | `pravin` | `pravin123` |

## Troubleshooting

-   **Database Connection Error**:
    If the app starts before the database is ready, it might fail to connect. Docker Compose handles this with `restart: always`, so it should self-correct after a few seconds.
-   **Port Conflicts**:
    Ensure ports `3000` (App) and `3306` (MySQL) are free on your host machine.

## Architecture

-   **App Service**: Node.js 18 (Alpine), Express.js
-   **DB Service**: MySQL 8.0
-   **Persistence**: MySQL data is stored in the `db_data` Docker volume.
