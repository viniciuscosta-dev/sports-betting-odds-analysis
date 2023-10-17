import sqlite3
import csv

# Connect to the SQLite database
conn = sqlite3.connect('C:/Users/pedrohamacher/Downloads/database.sqlite')
cursor = conn.cursor()

# Execute a query and fetch data
cursor.execute('SELECT * FROM football_data')
data = cursor.fetchall()

# Write the data to a CSV file
with open('Matérias PUC/23.2/Visu/data/football_data.csv', 'w', newline='', encoding='UTF-8') as csv_file:
    csv_writer = csv.writer(csv_file)
    csv_writer.writerow([i[0] for i in cursor.description])  # Write column headers
    csv_writer.writerows(data)

# Close the database connection
conn.close()
