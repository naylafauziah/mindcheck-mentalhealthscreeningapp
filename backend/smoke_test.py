import requests

BASE = 'http://127.0.0.1:5000'
results = []

# 1. Health
r = requests.get(f'{BASE}/health')
results.append(f'[1] HEALTH  | {r.status_code} | {r.text.strip()}')

# 2. Register
r = requests.post(f'{BASE}/api/auth/register',
    json={'name': 'TestUser', 'email': 'testmig@test.com', 'password': 'Test1234'})
results.append(f'[2] REGISTER | {r.status_code} | {r.text.strip()}')

# 3. Login
r = requests.post(f'{BASE}/api/auth/login',
    json={'email': 'testmig@test.com', 'password': 'Test1234'})
results.append(f'[3] LOGIN   | {r.status_code}')
data = r.json()
user_keys = list(data.get('user', {}).keys())
results.append(f'   user JSON keys => {user_keys}')
token = data.get('access_token', '')

headers = {'Authorization': f'Bearer {token}'}

# 4. Verify token
r = requests.get(f'{BASE}/api/auth/verify', headers=headers)
results.append(f'[4] VERIFY  | {r.status_code} | {r.text.strip()[:150]}')

# 5. Questions
r = requests.get(f'{BASE}/api/questions')
results.append(f'[5] QUESTIONS | {r.status_code}')
items = r.json()
if items:
    results.append(f'   first item keys => {list(items[0].keys())}')

# 6. History
r = requests.get(f'{BASE}/api/history', headers=headers)
results.append(f'[6] HISTORY | {r.status_code} | {r.text.strip()[:150]}')

# 7. Education
r = requests.get(f'{BASE}/api/education')
results.append(f'[7] EDUCATION | {r.status_code}')
items = r.json()
if items:
    results.append(f'   first item keys => {list(items[0].keys())}')
else:
    results.append('   (empty - no intervention data)')

# 8. Diagnosis (dummy 20 answers)
answers = [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0]
r = requests.post(f'{BASE}/api/diagnosis', json={'answers': answers}, headers=headers)
results.append(f'[8] DIAGNOSIS | {r.status_code} | {r.text.strip()[:200]}')

print('\n'.join(results))
