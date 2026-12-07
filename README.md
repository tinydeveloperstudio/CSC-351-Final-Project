# CSC-351-Final-Project

A database that is created and initialized using SQL for users to store graduate schools, students, faculty, and research projects for querying. It includes several test case scenarios. The GUI application was created with an LLM and can be run in Visual Studio code with Node.js and the MySQL extension installed.

# Graduate School Database Explorer + REST API

This project contains:
- `public/index.html` — the HTML/CSS/JavaScript visualizer.
- `server.js` — Node.js + Express API.
- `create_readonly_user.sql` — creates a MySQL account with SELECT-only permissions.

The API is designed for the schema in the supplied CSC 351 SQL file. Its database name is
`root-graduateSchoolDatabase`.

## 1. Prerequisites

- Node.js 20 or newer and npm
- MySQL Server with the Graduate School database already created and populated

## 2. Create a read-only MySQL account

1. Open MySQL Workbench or the MySQL command-line client as a database administrator.
2. Open `create_readonly_user.sql`.
3. Replace `REPLACE_WITH_A_STRONG_PASSWORD` with a strong password.
4. Execute the script.

The account is granted `SELECT` only. Do not run the API using your MySQL root account.

If MySQL and the API run on different machines, create a narrowly scoped MySQL account
for the API host rather than using `'%'` without restrictions. Adjust the host portion in
the SQL script and configure the database network/firewall accordingly.

## 3. Configure the API

From this project folder:

```bash
npm install
```

Copy a file named `.env` and copy the below section:

```env
PORT=3000
CLIENT_ORIGIN=http://localhost:5500,http://127.0.0.1:5500
MAX_ROWS=500
QUERY_TIMEOUT_MS=10000

DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=root-graduateSchoolDatabase
DB_USER=gradschool_reader
DB_PASSWORD=your_actual_password
```

Keep `.env` private. It is excluded by `.gitignore`. Never put database credentials in
`public/index.html` or any browser JavaScript.

## 4. Start the API

```bash
npm start
```

Expected startup message:

```text
Graduate School API listening at http://localhost:3000
```

Check the health endpoint in a browser:

`http://localhost:3000/api/health`

Expected response:

```json
{"status":"ok","database":"connected"}
```

## 5. Serve the visualizer

Do not open `public/index.html` by double-clicking it if your browser blocks API requests
from `file://`. Serve it from an allowed local web origin.

One simple option is VS Code's Live Server extension:
- Open this project folder in VS Code.
- Right-click `public/index.html`.
- Choose **Open with Live Server**.
- The default URL is usually `http://127.0.0.1:5500`.

The frontend already points to `http://localhost:3000`. If Live Server uses a different
port or host, add that exact origin to `CLIENT_ORIGIN` in `.env`, then restart the API.

## 6. API contract

### `GET /api/health`

Returns database connectivity status.

### `POST /api/query`

Request:

```json
{
  "sql": "SELECT SchoolID, SchoolName, SchoolCity FROM GradSchool LIMIT 100",
  "params": []
}
```

Filtered example (value is parameterized):

```json
{
  "sql": "SELECT * FROM GradSchool WHERE SchoolCity LIKE ? LIMIT 100",
  "params": ["%Milwaukee%"]
}
```

Response:

```json
{
  "columns": ["SchoolID", "SchoolName", "SchoolCity"],
  "rows": [
    {
      "SchoolID": 1,
      "SchoolName": "Carroll University",
      "SchoolCity": "Waukesha"
    }
  ]
}
```

## Security notes

- The API accepts one `SELECT` statement, rejects multiple statements and several
  dangerous SQL operations/functions, limits query length, parameter count, execution
  time, request rate, and result size.
- These checks are defense-in-depth, not a complete SQL parser or a substitute for
  database permissions. Use the dedicated SELECT-only MySQL account.
- Do not expose this development API directly to the public internet. For deployment,
  add authentication, HTTPS, stricter origin rules, monitoring, and appropriate network
  restrictions.
- SQL identifiers (such as table and column names) cannot be parameterized like values.
  The visualizer's table picker uses fixed table names; the backend database account
  should remain read-only.

## Note about the supplied SQL script

The uploaded SQL file contains a test statement near the end:

```sql
DELETE FROM GradSchool WHERE SchoolID = 3;
```

Running the entire script executes that deletion and, due to the schema's `ON DELETE CASCADE`
constraints, can also remove related student/faculty/project data. Review or comment out
that test DELETE before initializing the database if you want to retain all inserted sample
records.
