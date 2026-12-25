# DevOps Learning Project

This project runs a product catalog with a [React frontend](front/), a [Node.js API](back/) and PostgreSQL. [Docker Compose](docker-compose.yml) defines the three services.

The [course roadmap](docs/ROADMAP.md) covers server setup, deployment and monitoring.

## Pull request checks

For pull requests into `main`, [GitHub Actions](.github/workflows/ci.yml) checks the full diff. Changes under `front/` or `back/` trigger checks for the corresponding application. Changes under `.github/workflows/` trigger both.

When only this README changes, CI skips both applications. The required `CI result` job verifies that both skips match the detected changes.
