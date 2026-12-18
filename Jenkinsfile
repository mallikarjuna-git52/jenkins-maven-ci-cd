pipeline {
    agent any

    environment {
        APP_NAME = 'maven-practice'
        ENVIRONMENT = 'DEV'
        APP_VERSION = '1.0'
    }

    parameters {
        choice(
            name: 'DEPLOY_ENV',
            choices: ['DEV', 'QA', 'PROD'],
            description: 'Select deployment environment'
        )
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code'
            }
        }

        stage('Credentials Demo') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'github-credentials',
                    usernameVariable: 'GIT_USERNAME',
                    passwordVariable: 'GIT_TOKEN'
                )]) {
                    echo 'GitHub credentials loaded successfully'
                    echo "GitHub Username: ${GIT_USERNAME}"
                }
            }
        }

        stage('Secret Text Demo') {
            steps {
                withCredentials([string(
                    credentialsId: 'demo-api-token',
                    variable: 'API_TOKEN'
                )]) {
                    echo 'Secret text credential loaded successfully'
                    echo "API token is available: ${API_TOKEN != ''}"
		    sh 'if [ -n "$API_TOKEN" ]; then echo "Secret is available to shell"; fi'
                }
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
                echo "Selected Environment: ${params.DEPLOY_ENV}"

                sh 'mvn clean compile'
            }
        }

stage('Parallel Checks') {
    parallel {
        stage('Unit Tests') {
            steps {
                echo 'Running Unit Tests'
                sh 'mvn test'
            }
        }

        stage('Environment Check') {
            steps {
                echo 'Checking Java Environment'
                sh 'java -version'
                sh 'mvn -version'
            }
        }
    }
}

        stage('Package') {
            steps {
                sh 'mvn package'
            }
        }
	        stage('Deploy to DEV') {
            when {
                expression {
                    params.DEPLOY_ENV == 'DEV'
                }
            }
            steps {
                echo 'Deploying application to DEV environment'
            }
        }

        stage('Deploy to QA') {
            when {
                expression {
                    params.DEPLOY_ENV == 'QA'
                }
            }
            steps {
                echo 'Deploying application to QA environment'
            }
        }

stage('Deploy to PROD') {
    when {
        expression {
            params.DEPLOY_ENV == 'PROD'
        }
    }
    input {
        message 'Do you approve deployment to PROD?'
        ok 'Approve Deployment'
        submitterParameter 'APPROVED_BY'
    }
    steps {
        echo "Production deployment approved for ${params.DEPLOY_ENV}"
        echo "Deployment approved by: ${env.APPROVED_BY}"
        echo 'Deploying application to PROD environment'
	echo "Job Name: ${env.JOB_NAME}"
	echo "Build Number: ${env.BUILD_NUMBER}"
	echo "Deployment Environment: ${params.DEPLOY_ENV}"
    }
}
 }

    post {
        always {
	    junit 'target/surefire-reports/*.xml'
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
	unstable {
    	    echo 'Build is unstable. Please check test results.'
        }
	changed {
            echo 'Build status has changed compared to the previous build.'
        }
	aborted {
            echo 'Pipeline was manually aborted!'
        }
    }
}
