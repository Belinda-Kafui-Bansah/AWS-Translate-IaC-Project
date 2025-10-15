import boto3
import json
import urllib.parse

s3_client = boto3.client('s3')
translate_client = boto3.client('translate')

def lambda_handler(event, context):
    # Get the S3 bucket and file name from the event
    bucket = event['Records'][0]['s3']['bucket']['name']
    key = urllib.parse.unquote_plus(event['Records'][0]['s3']['object']['key'])

    # Read the JSON file from S3
    response = s3_client.get_object(Bucket=bucket, Key=key)
    data = json.loads(response['Body'].read().decode('utf-8'))

    # Extract language and text
    source_lang = data['source_language']
    target_lang = data['target_language']
    text = data['text']

    # Translate the text
    translation_response = translate_client.translate_text(
        Text=text,
        SourceLanguageCode=source_lang,
        TargetLanguageCode=target_lang
    )

    # Prepare the translated output
    translated_data = {
        "source_language": source_lang,
        "target_language": target_lang,
        "original_text": text,
        "translated_text": translation_response['TranslatedText']
    }

    # Save translated data as JSON
    output_key = f"translated_{key}"
    s3_client.put_object(
        Bucket='response-bucket-iac-15102025',  # Update with Terraform-provisioned bucket
        Key=output_key,
        Body=json.dumps(translated_data, indent=4),
        ContentType='application/json'
    )

    return {
        'statusCode': 200,
        'body': json.dumps(f'Successfully translated and uploaded to {output_key}')
    }