import boto3
import json

ecr = boto3.client('ecr')
cp = boto3.client('codepipeline')

def lambda_handler(event, context):
    job_id = event['CodePipeline.job']['id']
    
    try:
        user_parameters = json.loads(event['CodePipeline.job']['data']['actionConfiguration']['configuration']['UserParameters'])
        repository_name = user_parameters['repository_name']
        image_tag = 'latest'

        response = ecr.describe_image_scan_findings(
            repositoryName=repository_name,
            imageId={'imageTag': image_tag}
        )
        
        findings = response.get('imageScanFindings', {}).get('findings', [])
        critical_count = 0
        
        for finding in findings:
            if finding['severity'] == 'CRITICAL':
                critical_count += 1
        
        if critical_count > 0:
            message = f"SKYSHIFT SECURITY GATE FAILED: {critical_count} CRITICAL vulnerabilities found."
            cp.put_job_failure_result(
                jobId=job_id,
                failureDetails={'message': message, 'type': 'JobFailed'}
            )
        else:
            cp.put_job_success_result(jobId=job_id)
            
    except Exception as e:
        cp.put_job_failure_result(
            jobId=job_id, 
            failureDetails={'message': str(e), 'type': 'JobFailed'}
        )