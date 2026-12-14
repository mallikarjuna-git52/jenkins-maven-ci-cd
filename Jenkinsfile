pipeline {
    agent any
    environment {
    APP_NAME = 'maven-practice'
    ENVIRONMENT = 'DEV'
    APP_VERSION = '1.0'
}

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code'
            }
        }

        stage('Build') {
            steps {
		echo "Application: ${APP_NAME}"
                echo "Environment: ${ENVIRONMENT}"
                echo "Version: ${APP_VERSION}"
		echo "Build Number: ${BUILD_NUMBER}"
                echo "Build ID: ${BUILD_ID}"
                echo "Job Name: ${JOB_NAME}"
                echo "Workspace: ${WORKSPACE}"
                echo "Build URL: ${BUILD_URL}"
                sh 'mvn clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn test'
            }
        }

        stage('Package') {
            steps {
                sh 'mvn package'
            }
        }
    }
    post {
        always {
            echo 'Pipeline execution completed.'
        }
        success {
            echo 'Build successful!'
        }
        failure {
            echo 'Build failed!'
        }
        cleanup {
            echo 'Cleaning up after pipeline execution.'
        }
    }
}
