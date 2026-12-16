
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
    }
}
