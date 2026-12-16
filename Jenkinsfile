
def runCommand(String command, boolean returnStatus = false) {
    if (isUnix()) {
        return sh(script: command, returnStatus: returnStatus)
    }
    return bat(script: command, returnStatus: returnStatus)
}

pipeline {
    agent any

    tools {
        jdk 'Java'
    }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }

    environment {
        DOCKER_IMAGE = "burger-petclinic:${env.BUILD_NUMBER}"
    }

    stages {
        stage('Operations') {
            steps {
                checkout scm
            }
        }

        stage('Application') {
            steps {
                dir('app') {
                    git url: 'https://github.com/spring-projects/spring-petclinic.git',
                        branch: 'main'
                }
            }
        }

        stage('Environment') {
            steps {
                script {
                    runCommand('java -version')
                    runCommand('docker version')
                }
            }
        }

        stage('Build') {
            steps {
                dir('app') {
                    script {
                        if (isUnix()) {
                            sh 'sh ./mvnw -B "-Dtest=!PostgresIntegrationTests,!MySqlIntegrationTests" clean package'
                        } else {
                            bat 'mvnw.cmd -B "-Dtest=!PostgresIntegrationTests,!MySqlIntegrationTests" clean package'
                        }
                    }
                }
            }
            post {
                always {
                    junit testResults: 'app/target/surefire-reports/*.xml',
                        allowEmptyResults: true
                }
            }
        }

        stage('Image') {
            steps {
                script {
                    docker.build(env.DOCKER_IMAGE)
                    echo "Obraz Petclinic: ${env.DOCKER_IMAGE}"
                }
            }
        }

        stage('Network') {
            steps {
                script {
                    if (runCommand('docker network inspect burger-net', true) != 0) {
                        runCommand('docker network create burger-net')
                    }
                }
            }
        }

        stage('Database') {
            steps {
                script {
                    runCommand('docker volume create burger-db-data')

                    if (runCommand('docker container inspect burger-db', true) != 0) {
                        runCommand('docker run -d --name burger-db --network burger-net --mount type=volume,source=burger-db-data,target=/var/lib/postgresql/data -e POSTGRES_DB=petclinic -e POSTGRES_USER=petclinic -e POSTGRES_PASSWORD=petclinic postgres:17-alpine')
                    }

                    runCommand('docker start burger-db')
                }

                retry(15) {
                    sleep time: 2, unit: 'SECONDS'
                    script {
                        runCommand('docker exec burger-db pg_isready -U petclinic -d petclinic')
                    }
                }
            }
        }

        stage('Run') {
            steps {
                script {
                    runCommand('docker rm -f burger-petclinic', true)

                    runCommand("docker run -d --name burger-petclinic --network burger-net -p 127.0.0.1:8090:8080 --env-file petclinic.env ${env.DOCKER_IMAGE}")
                }
            }
        }

        stage('After Run') {
            steps {
                script {
                    runCommand('docker ps --filter name=burger-petclinic')
                }
                echo 'Run zakonczony. Jenkins wykonuje kolejny etap.'
            }
        }

        stage('Connection') {
            steps {
                script {
                    runCommand('docker run --rm --network burger-net curlimages/curl:8.18.0 --fail --silent --show-error --retry 30 --retry-connrefused --retry-delay 2 --max-time 5 http://burger-petclinic:8080/actuator/health')
                }
            }
        }

        stage('Proxy') {
            steps {
                script {
                    def proxyImage = "burger-proxy:${env.BUILD_NUMBER}"

                    docker.build(proxyImage, 'nginx')

                    runCommand("docker run --rm --network burger-net ${proxyImage} nginx -t")

                    runCommand('docker rm -f burger-proxy', true)

                    runCommand("docker run -d --name burger-proxy --network burger-net -p 127.0.0.1:8091:80 ${proxyImage}")
                }
            }
        }

        stage('Entry Point') {
            steps {
                script {
                    runCommand('docker run --rm --network burger-net curlimages/curl:8.18.0 --fail --silent --show-error --retry 5 --retry-connrefused --retry-delay 2 --max-time 5 http://burger-proxy/')
                }
            }
        }

        stage('Database Backup') {
            steps {
                script {
                    runCommand('docker exec burger-db pg_dump -U petclinic -d petclinic -f /tmp/petclinic.sql')

                    runCommand('docker cp burger-db:/tmp/petclinic.sql petclinic-backup.sql')
                }

                archiveArtifacts artifacts: 'petclinic-backup.sql'
            }
        }

        stage('Restore Check') {
            steps {
                script {
                    runCommand('docker exec burger-db dropdb --if-exists -U petclinic petclinic_restore')

                    runCommand('docker exec burger-db createdb -U petclinic petclinic_restore')

                    runCommand('docker exec burger-db psql -v ON_ERROR_STOP=1 -U petclinic -d petclinic_restore -f /tmp/petclinic.sql')

                    runCommand('docker exec burger-db psql -U petclinic -d petclinic -c "SELECT count(*) FROM owners"')

                    runCommand('docker exec burger-db psql -U petclinic -d petclinic_restore -c "SELECT count(*) FROM owners"')
                }
            }
        }
    }
}
