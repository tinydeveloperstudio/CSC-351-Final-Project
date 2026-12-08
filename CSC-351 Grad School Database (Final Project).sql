CREATE DATABASE IF NOT EXISTS `root-graduateSchoolDatabase`;
USE `root-graduateSchoolDatabase`;

/*A grad school needs all the values to exist, so all are not null*/
CREATE TABLE GradSchool (
	SchoolID	INT			NOT NULL AUTO_INCREMENT,
    SchoolName	CHAR(45)	NOT NULL,
    SchoolCity	CHAR(25)	NOT NULL,
    SchoolEmail	CHAR(40)	NOT NULL,
    
    CONSTRAINT SchoolPK
		PRIMARY KEY (SchoolID),
	
    CONSTRAINT SchoolAK1
		UNIQUE (SchoolName, SchoolCity)
);

/*Test queries*/
INSERT INTO GradSchool (SchoolName, SchoolCity, SchoolEmail) 
Values	("Carroll University", "Waukesha", "carrollu@example.edu"),
		("Massachussetts Institute of Technology", "Cambridge", "mit@example.edu"),
        ("Stanford University", "Stanford", "stanford@example.edu"),
        ("University of Wisconsin - Madison", "Madison", "uwmadison@example.edu"),
        ("New York University", "New York City", "nyu@example.edu"),
        ("Carnegie Mellon University", "Pittsburgh", "cmu@example.edu"),
        ("Marquette University", "Milwaukee", "marquette@example.edu"),
		("University of Wisconsin - Milwaukee", "Milwaukee", "uwmilwaukee@example.edu"),
        ("University of Texas - Austin", "Austin", "uta@example.edu"),
        ("University of California - San Diego", "San Diego", "ucsd@example.edu"),
		("University of California - Berkeley", "Berkeley", "ucb@example.edu"),
        ("University of California - Los Angeles", "Los Angeles", "ucla@example.edu"),
        ("University of California - Davis", "Davis", "ucd@example.edu"),
        ("University of California - Santa Barbara", "Santa Barbara", "ucsb@example.edu"),
        ("University of Chicago", "Chicago", "uchicago@example.edu"),
        ("Northwestern University", "Chicago", "northwestern@example.edu"),
        ("University of Illinois - Urbana Champaign", "Urbana Champaign", "uiuc@example.edu"),
        ("University of Nevada - Reno", "Reno", "unr@example.edu");
        
SELECT * FROM GradSchool;

SELECT * FROM GradSchool WHERE SchoolCity LIKE "Milwaukee";

/*Query to test if duplicate schools can be entered with name and city*
INSERT INTO GradSchool (SchoolName, SchoolCity, SchoolEmail) 
Values	("Carroll University", "Waukesha", "carrollu@example.edu");
*Will error if the entries above are inserted*/

/*Query to test if schools with null can be entered*
INSERT INTO GradSchool (SchoolName, SchoolCity, SchoolEmail) 
Values	(null, null, "carrollu@example.edu");
*Will error if the entries above are inserted*/


/*A department needs all the values to exist, so not null*/
CREATE TABLE Department (
	DepartmentID	INT				NOT NULL AUTO_INCREMENT,
    DepartmentName	CHAR(60)		NOT NULL,
    
    CONSTRAINT		DepartmentPK	PRIMARY KEY (DepartmentID)
);

/*Query to test if departments with null can be entered*
INSERT INTO Department (DepartmentName) 
Values	(null);
*Will error if the entries above are inserted*/

/*Test queries*/
INSERT INTO Department (DepartmentName) 
Values	("Business"),
		("Science"),
        ("Math"),
        ("English"),
        ("Arts"),
        ("Engineering"),
        ("Technology"),
        ("Social Sciences"),
        ("Medicine"),
        ("Law"),
        ("Education");
        
SELECT * FROM Department ORDER BY (DepartmentName) DESC;

/*A student needs all the values to exist, so not null*/
CREATE TABLE Student (
	StudentID		INT				NOT NULL AUTO_INCREMENT,
    StudentName		CHAR(30)		NOT NULL,
    DepartmentID	INT				NOT NULL,
    SchoolID		INT				NOT NULL,
    StudentEmail	CHAR(30)		NOT NULL,
    StudentMajor	CHAR(30)		NOT NULL,
    
    CONSTRAINT		StudentPK		PRIMARY KEY (StudentID),
    CONSTRAINT		SchoolFK		FOREIGN KEY (SchoolID)
									REFERENCES GradSchool(SchoolID)
                                    ON DELETE CASCADE
                                    ON UPDATE CASCADE,
	CONSTRAINT		DepartmentFK	FOREIGN KEY (DepartmentID)
									REFERENCES Department(DepartmentID)
                                    ON DELETE CASCADE
                                    ON UPDATE CASCADE,
	CONSTRAINT		StudentDeptAK	UNIQUE (StudentName, DepartmentID),
    CONSTRAINT		StudentSchoolAK	UNIQUE (StudentName, SchoolID),
    CONSTRAINT		StudeentAK		UNIQUE (StudentID, SchoolID)
);

/*Test queries*/
INSERT INTO Student (StudentName, DepartmentID, SchoolID, StudentEmail, StudentMajor) 
Values	("John Smith", 2, 3, "jsmith@example.edu", "Physics"),
		("Timmy Turner", 1, 1, "tturner@example.edu", "Business Administration"),
        ("Yasmine Romero", 11, 7, "yromero@example.edu", "Special Education"),
        ("Ella O'Neil", 5, 4, "eoneil@example.edu", "Graphic Design"),
        ("Brock Nelson", 6, 2, "bnelson@example.edu", "Electrical Engineering"),
        ("Beck Bledsoe", 7, 2, "bbledsoe@example.edu", "Computer Science"),
        ("Frank Sonata", 3, 8, "fsonata@example.edu", "Quantum Computing"),
        ("Herm Tykes", 9, 12, "htykes@example.edu", "Vascular Medicine"),
        ("Ashlyn Dira", 5, 16, "adira@example.edu", "Illustration"),
        ("Emily Gerald", 11, 14, "egerald@example.edu", "EMT Education"),
        ("Paige Yunne", 5, 4, "pyunne@example.edu", "Broadway Theatre"),
        ("Phillip Jankero", 1, 7, "pjankero@example.edu", "Investing"),
        ("Jennifer Romanov", 10, 13, "jromanav@example.edu", "Defense Law");

/*Test query for duplicate students. Students can only belong to one department, & school, and have one ID*
INSERT INTO Student (StudentName, DepartmentID, SchoolID, StudentEmail, StudentMajor)
VALUES ("John Smith", 2, 5, "jsmish@example.edu", "Physics");
*Will fail if the entries above are inserted*/

/*Query to test if students with null can be entered*
INSERT INTO Student (StudentName, DepartmentID, SchoolID, StudentEmail, StudentMajor) 
Values	(null, null, 3, null, null);
*Will error if the entries above are inserted*/

SELECT Student.StudentName, GradSchool.SchoolName 
FROM Student JOIN GradSchool WHERE Student.SchoolID = GradSchool.SchoolID
AND GradSchool.SchoolID = 2;

/*A faculty member needs all the values to exist, so not null*/
CREATE TABLE Faculty (
	FacultyID		INT				NOT NULL AUTO_INCREMENT,
    FacultyName		CHAR(30)		NOT NULL,
    DepartmentID	INT				NOT NULL,
    SchoolID		INT				NOT NULL,
    FacultyEmail	CHAR(30)		NOT NULL,
    
    CONSTRAINT		FacultyPK			PRIMARY KEY (FacultyID),
    CONSTRAINT		FacultyDepartmentFK	FOREIGN KEY (DepartmentID)
										REFERENCES Department(DepartmentID)
										ON DELETE CASCADE
                                        ON UPDATE CASCADE,
	CONSTRAINT		FacultySchoolFK		FOREIGN KEY (SchoolID)
										REFERENCES GradSchool(SchoolID)
										ON DELETE CASCADE
                                        ON UPDATE CASCADE,
	CONSTRAINT		FacultyDeptFK		UNIQUE (FacultyName, DepartmentID),
    CONSTRAINT		FacultySchoolAK		UNIQUE (FacultyName, SchoolID),
    CONSTRAINT		FacultyAK			UNIQUE (FacultyID, SchoolID)
);

/*Test queries*/
INSERT INTO Faculty (FacultyName, DepartmentID, SchoolID, FacultyEmail) 
Values	("Dr. Harry Potter", 2, 3, "hpotter@example.edu"),
		("Dr. Ron Swanson", 1, 1, "rswanson@example.edu"),
        ("Dr. Mike Craft", 11, 7, "mcraft@example.edu"),
        ("Dr. Joseph Nail", 5, 4, "jnail@example.edu"),
        ("Dr. Wyatt Harm", 6, 2, "wharm@example.edu"),
        ("Dr. Hermione Granger", 7, 2, "hgranger@example.edu"),
        ("Dr. Anya Pashkov", 3, 8, "apashkov@example.edu"),
        ("Dr. Tim Jule", 9, 12, "tjule@example.edu"),
        ("Dr. Kevin Ballas", 5, 16, "kballas@example.edu"),
        ("Dr. Edison Ford", 11, 14, "eford@example.edu"),
        ("Dr. June Gyro", 5, 4, "jgyro@example.edu"),
        ("Dr. Glen Jean", 1, 7, "gjean@example.edu"),
        ("Dr. Adam Hand", 10, 13, "ahand@example.edu");

/*Test query for duplicate faculty (cannot have duplicates)*
INSERT INTO Faculty (FacultyName, DepartmentID, SchoolID, FacultyEmail) 
Values	("Dr. Harry Potter", 2, 3, "hpotter@example.edu");
*Will error if the entries above are inserted*/

/*Query to test if faculty with null can be entered*
INSERT INTO Faculty (FacultyName, DepartmentID, SchoolID, FacultyEmail) 
Values	(null, null, 3, null);
*Will error if the entries above are inserted*/

SELECT Faculty.FacultyName, GradSchool.SchoolName, Department.DepartmentName, Faculty.SchoolID
FROM Faculty JOIN GradSchool JOIN Department
WHERE Faculty.DepartmentID = Department.DepartmentID 
AND Faculty.SchoolID = GradSchool.SchoolID 
ORDER BY (Faculty.FacultyID) ASC;

/*A project needs all the values except an end date to exist, so not null for everything except end date*/
CREATE TABLE Project (
	ProjectID			INT				NOT NULL AUTO_INCREMENT,
    StudentID			INT				NOT NULL,
    FacultyID			INT				NOT NULL,
    ProjectName			CHAR(60)		NOT NULL,
    StartDate			DATE			NOT NULL,
    EndDate				DATE			NULL,
    SchoolID			INT				NOT NULL,
    
    CONSTRAINT			ProjectPK					PRIMARY KEY (ProjectID, StudentID, FacultyID),
    CONSTRAINT			ProjectStudentFK			FOREIGN KEY (StudentID, SchoolID)
													REFERENCES Student(StudentID, SchoolID)
                                                    ON DELETE CASCADE
                                                    ON UPDATE CASCADE,
	CONSTRAINT			ProjectFacultyFK			FOREIGN KEY (FacultyID, SchoolID)
													REFERENCES Faculty(FacultyID, SchoolID)
                                                    ON DELETE CASCADE
                                                    ON UPDATE CASCADE
);

/*Test Queries*/
INSERT INTO Project (StudentID, FacultyID, ProjectName, StartDate, EndDate, SchoolID) 
Values	(1, 1, "Aerospace Principles for Efficient Space Travel", '2025-01-07', '2026-06-07', 3),
		(2, 2, "Personal Affairs and Their Affect on Stocks", '2026-12-05', NULL, 1),
		(3, 3, "Educational Quality as it Evolves with AI", '2026-07-25', NULL, 7),
		(4, 4, "Art, Technology, and Their Intersection", '2026-11-02', NULL, 4),
        (5, 5, "Reverse Engineering Soup - What Does it Become?", '2022-03-24', '2024-12-09', 2),
        (6, 6, "Understanding How LLMs Are Affecting Society", '2021-09-08', '2023-10-12', 2),
        (7, 7, "Fibonnacci's Sequence and Examples in Life", '2026-12-02', NULL, 8),
        (8, 8, "Vascular Technology as it is Applied in the World", '2026-08-25', NULL, 12);

/*Test query for student and faculty from different schools*
INSERT INTO Project (StudentID, FacultyID, ProjectName, StartDate, EndDate, SchoolID) 
Values	(1, 2, "Aerospace Principles for Efficient Space Travel", '2025-01-07', '2026-06-07', 3);
*Will error if the above entries are inserted*/

/*Query to test if faculty with null can be entered*
INSERT INTO Project (StudentID, FacultyID, ProjectName, StartDate, EndDate, SchoolID) 
Values	(1, 2, null, '2025-01-07', '2026-06-07', 3);
*Will error if the entries above are inserted*/
        
SELECT Student.StudentName, Faculty.FacultyName, Project.ProjectName, Project.StartDate, Project.EndDate, Project.ProjectID
FROM Project JOIN Student JOIN Faculty
WHERE Project.StudentID = Student.StudentID
AND Project.FacultyID = Faculty.FacultyID;

SELECT * FROM Project;


/*An academic project needs all the values to exist, so not null*/
CREATE TABLE Academic (
	ProjectID					INT				UNIQUE NOT NULL,
    TopicDescription			TEXT			NOT NULL,
    
    CONSTRAINT			ProjectPK				PRIMARY KEY (ProjectID),
    CONSTRAINT			AcademicProjectFK		FOREIGN KEY (ProjectID)
												REFERENCES Project(ProjectID)
												ON DELETE CASCADE
                                                ON UPDATE CASCADE
);

/*Test queries*/
INSERT INTO Academic (ProjectID, TopicDescription) 
Values	(1, "Explores the various applications of aerospace principles in real world scenarios."),
		(2, "Researches how personal information about business CEOs can affect their business's stock."),
        (3, "Finds examples of AI being used in regards to education and how they affect students.");

SELECT DISTINCT Project.ProjectName, Academic.TopicDescription, Student.StudentName, Faculty.FacultyName, Project.SchoolID
FROM Academic JOIN Project JOIN Faculty JOIN Student
WHERE Academic.ProjectID = Project.ProjectID
AND Project.StudentID = Student.StudentID
AND Project.FacultyID = Faculty.FacultyID;

/*Query to test if faculty with null can be entered*
INSERT INTO Academic (ProjectID, TopicDescription) 
Values	(1, null);
*Will error if the entries above are inserted*/

/*A personal project needs all the values to exist, so not null*/
CREATE TABLE Personal (
	ProjectID					INT				UNIQUE NOT NULL,
    TopicDescription			TEXT			NOT NULL,
    
    CONSTRAINT			ProjectPersonalPK		PRIMARY KEY (ProjectID),
    CONSTRAINT			PersonalProjectFK		FOREIGN KEY (ProjectID)
												REFERENCES Project(ProjectID)
												ON DELETE CASCADE
                                                ON UPDATE CASCADE
);

/*Test Queries*/
INSERT INTO Personal (ProjectID, TopicDescription) 
Values	(4, "Dives into the areas of intersection between art and technology in media."),
		(5, "Researches and reverse engineers various soup recipes to understand what went into the process of creating them.");

SELECT DISTINCT Project.ProjectName, Personal.TopicDescription, Student.StudentName, Faculty.FacultyName, Project.SchoolID
FROM Personal JOIN Project JOIN Faculty JOIN Student
WHERE Personal.ProjectID = Project.ProjectID
AND Project.StudentID = Student.StudentID
AND Project.FacultyID = Faculty.FacultyID;

/*Query to test if faculty with null can be entered*
INSERT INTO Personal (ProjectID, TopicDescription) 
Values	(1, null);
*Will error if the entries above are inserted*/

/*A professional project needs all the values to exist, so not null*/
CREATE TABLE Professional (
	ProjectID					INT				UNIQUE NOT NULL,
    TopicDescription			TEXT			NOT NULL,
    
    CONSTRAINT			ProjectProfessionalPK	PRIMARY KEY (ProjectID),
    CONSTRAINT			ProfessionalProjectFK	FOREIGN KEY (ProjectID)
												REFERENCES Project(ProjectID)
												ON DELETE CASCADE
                                                ON UPDATE CASCADE
);

/*Test queries*/
INSERT INTO Professional (ProjectID, TopicDescription) 
Values	(6, "Explores how LLMs are used in the world and how they affect society's views on the world."),
		(7, "Finds various examples of Fibonnacci's sequence seen in the world and explores their meanings."),
        (8, "Researches modern vascular technology, its uses in the industry, and how it can be improved.");

SELECT DISTINCT Project.ProjectName, Professional.TopicDescription, Student.StudentName, Faculty.FacultyName, Project.SchoolID
FROM Professional JOIN Project JOIN Faculty JOIN Student
WHERE Professional.ProjectID = Project.ProjectID
AND Project.StudentID = Student.StudentID
AND Project.FacultyID = Faculty.FacultyID;

/*Query to test if faculty with null can be entered*
INSERT INTO Professional (ProjectID, TopicDescription) 
Values	(1, null);
*Will error if the entries above are inserted*/


/*Deletion Test query*
DELETE FROM GradSchool WHERE SchoolID = 18;
SELECT * FROM Faculty WHERE SchoolID = 18;
SELECT * FROM Student WHERE SchoolID = 18;
SELECT * FROM Project WHERE SchoolID = 18;
SELECT * FROM GradSchool;
/*Deletes the last test school in the database*/

/*Reinsert the deleted test data if desired*
INSERT INTO GradSchool (SchoolName, SchoolCity, SchoolEmail) 
Values	("University of Nevada - Reno", "Reno", "unr@example.edu");
/*Uncomment to insert*/
