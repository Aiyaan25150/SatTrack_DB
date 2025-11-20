import mysql.connector

# Connect to database
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="root123",
    database="satdb",
    ssl_disabled=True
)

cursor = conn.cursor()

# Read and execute the SQL file
with open('add_more_satellites.sql', 'r', encoding='utf-8') as f:
    sql_content = f.read()
    
# Split by semicolons and execute each statement
statements = sql_content.split(';')
for statement in statements:
    statement = statement.strip()
    if statement and not statement.startswith('--'):
        try:
            cursor.execute(statement)
        except Exception as e:
            print(f"Error executing statement: {e}")
            print(f"Statement: {statement[:100]}...")

conn.commit()

# Verify the count
cursor.execute("SELECT COUNT(*) FROM satellite")
count = cursor.fetchone()[0]
print(f"\nTotal satellites in database: {count}")

cursor.close()
conn.close()

print("Import completed successfully!")
