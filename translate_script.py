import boto3
import json

# Initialize AWS clients
s3_client = boto3.client('s3')
translate_client = boto3.client('translate')

# Load the input JSON file
with open('input1.json', 'r') as file:
    data = json.load(file)

# Extract language and text
source_lang = data['source_language']
target_lang = data['target_language']
text = data['text']

# Translate the text
response = translate_client.translate_text(
    Text=text,
    SourceLanguageCode=source_lang,
    TargetLanguageCode=target_lang
)

# Prepare the translated output
translated_data = {
    "source_language": source_lang,
    "target_language": target_lang,
    "original_text": text,
    "translated_text": response['TranslatedText']
}

# Save translated data to a new JSON file
output_file = 'translated_output.json'
with open(output_file, 'w') as file:
    json.dump(translated_data, file, indent=4)

# Upload to S3 response bucket
bucket_name = 'response-bucket15102025'  # Update with your Terraform-provisioned bucket
s3_client.upload_file(output_file, bucket_name, output_file)

print(f"Translated text uploaded to {bucket_name}/{output_file}")