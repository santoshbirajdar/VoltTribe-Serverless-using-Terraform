import json
import boto3
from decimal import Decimal

# Connect to DynamoDB
dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('VoltTribeVisitors')

# Helper class to convert DynamoDB Decimal to Integer
class DecimalEncoder(json.JSONEncoder):
    def default(self, obj):
        if isinstance(obj, Decimal):
            return int(obj)
        return super(DecimalEncoder, self).default(obj)

def lambda_handler(event, context):
    # 1. Get current views (Create if not exists)
    try:
        response = table.get_item(Key={'id': '1'})
        if 'Item' in response:
            views = response['Item']['views']
        else:
            views = 0
    except Exception:
        views = 0
    
    # 2. Add 1 and save
    views = views + 1
    table.put_item(Item={'id': '1', 'views': views})
    
    # 3. Return ONLY body and status. Terraform handles CORS headers!
    return {
        'statusCode': 200,
        'body': json.dumps(views, cls=DecimalEncoder)
    }