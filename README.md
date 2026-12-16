
## PostgreSQL

Petclinic uses PostgreSQL instead of the default H2 database.

- Database container: burger-db
- Database name: petclinic
- Database user: petclinic
- Database port: 5432
- Docker network: burger-net
- Persistent volume: burger-db-data

## Data persistence

Petclinic connects to PostgreSQL using the postgres Spring profile.

Application containers can be replaced without losing
the data stored in PostgreSQL.

The PostgreSQL data directory is stored in the Docker
volume burger-db-data.

## Persistence test

A test owner was created through the Petclinic interface:

- First name: Ada
- Last name: Burger
- City: Warszawa

After rebuilding and replacing the application container,
the owner was still available in Petclinic.
