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
        ("Marquette University", "Milwaukee", "marquette@example.edu");
        
INSERT INTO GradSchool (SchoolName, SchoolCity, SchoolEmail)
VALUES	("University of Wisconsin - Milwaukee", "Milwaukee", "uwmilwaukee@example.edu");

SELECT * FROM GradSchool;

SELECT * FROM GradSchool WHERE SchoolCity LIKE "Milwaukee";


/*A department needs all the values to exist, so not null*/
CREATE TABLE Department (
	DepartmentID	INT				NOT NULL AUTO_INCREMENT,
    DepartmentName	CHAR(60)		NOT NULL,
    
    CONSTRAINT		DepartmentPK	PRIMARY KEY (DepartmentID)
);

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
                                    ON DELETE CASCADE,
	CONSTRAINT		DepartmentFK	FOREIGN KEY (DepartmentID)
									REFERENCES Department(DepartmentID)
                                    ON DELETE CASCADE
);

/*Test queries*/
INSERT INTO Student (StudentName, DepartmentID, SchoolID, StudentEmail, StudentMajor) 
Values	("John Smith", 2, 3, "jsmith@example.edu", "Physics"),
		("Timmy Turner", 1, 1, "tturner@example.edu", "Business Administration"),
        ("Yasmine Romero", 11, 7, "yromero@example.edu", "Special Education"),
        ("Ella O'Neil", 5, 4, "eoneil@example.edu", "Illustration"),
        ("Brock Nelson", 6, 2, "bnelson@example.edu", "Electrical Engineering"),
        ("Beck Bledsoe", 7, 2, "bbledsoe@example.edu", "Computer Science");
        
SELECT Student.StudentName, GradSchool.SchoolName 
FROM Student JOIN GradSchool WHERE Student.SchoolID = GradSchool.SchoolID
AND GradSchool.SchoolID = 2;

/*A patient needs all the values to exist, so not null*/
CREATE TABLE Faculty (
	FacultyID		INT				NOT NULL AUTO_INCREMENT,
    FacultyName		CHAR(30)		NOT NULL,
    DepartmentID	INT				NOT NULL,
    SchoolID		INT				NOT NULL,
    FacultyEmail	CHAR(30)		NOT NULL,
    
    CONSTRAINT		FacultyPK			PRIMARY KEY (FacultyID),
    CONSTRAINT		FacultyDepartmentFK	FOREIGN KEY (DepartmentID)
										REFERENCES Department(DepartmentID)
										ON DELETE CASCADE,
	CONSTRAINT		FacultySchoolFK		FOREIGN KEY (SchoolID)
										REFERENCES GradSchool(SchoolID)
										ON DELETE CASCADE
);

/*Test queries*/
INSERT INTO Faculty (FacultyName, DepartmentID, SchoolID, FacultyEmail) 
Values	("Dr. Jane Doe", 7, 6, "jdoe@example.edu"),
		("Dr. Hannah Umbridge", 11, 7, "humbridge@example.edu"),
        ("Dr. Sam Jackson", 1, 3, "sjackson@example.edu"),
        ("Dr. Cameron Neetz", 4, 4, "cneetz@example.edu"),
        ("Dr. Noah Hun", 4, 1, "nhun@example.edu"),
        ("Dr. Tina Wayne", 9, 5, "twayne@example.edu"),
        ("Dr. Quinn Tio", 6, 2, "qtio@example.edu");

SELECT Faculty.FacultyName, GradSchool.SchoolName, Department.DepartmentName
FROM Faculty JOIN GradSchool JOIN Department
WHERE Faculty.DepartmentID = Department.DepartmentID 
AND Faculty.SchoolID = GradSchool.SchoolID 
ORDER BY (Faculty.DepartmentID) ASC;

/*A project needs all the values except an end date to exist, so not null for everything except end date*/
CREATE TABLE Project (
	ProjectID			INT				NOT NULL AUTO_INCREMENT,
    StudentID			INT				NOT NULL,
    FacultyID			INT				NOT NULL,
    ProjectName			CHAR(60)		NOT NULL,
    StartDate			DATE			NOT NULL,
    EndDate				DATE			NULL,
    
    CONSTRAINT			ProjectPK					PRIMARY KEY (ProjectID, StudentID, FacultyID),
    CONSTRAINT			ProjectStudentFK			FOREIGN KEY (StudentID)
													REFERENCES Student(StudentID)
                                                    ON DELETE CASCADE,
	CONSTRAINT			ProjectFacultyFK			FOREIGN KEY (FacultyID)
													REFERENCES Faculty(FacultyID)
                                                    ON DELETE CASCADE
);

/*Test Queries*/
INSERT INTO Project (StudentID, FacultyID, ProjectName, StartDate, EndDate) 
Values	(1, 1, "Machine Learning in Aerospace Applications", '2026-07-25', NULL),
		(2, 2, "Education as it Evolves with AI", '2026-11-02', NULL),
        (3, 3, "Curating Business Practices to Gameified Futures", '2025-01-07', '2026-06-07'),
        (4, 4, "Using Shakespeare to Define Modern English", '2021-09-08', '2023-10-12'),
        (5, 5, "Communication Accessibility - Why is it Necessary?", '2026-12-02', NULL),
        (6, 6, "Vascular Sonography and Recent Technological Improvements", '2026-08-25', NULL);
        
SELECT Student.StudentName, Faculty.FacultyName, Project.ProjectName, Project.StartDate, Project.EndDate
FROM Project JOIN Student JOIN Faculty
WHERE Project.StudentID = Student.StudentID
AND Project.FacultyID = Faculty.FacultyID;


/*An academic project needs all the values to exist, so not null*/
CREATE TABLE Academic (
	ProjectID					INT				NOT NULL,
    TopicDescription			TEXT			NOT NULL,
    
    CONSTRAINT			ProjectPK				PRIMARY KEY (ProjectID),
    CONSTRAINT			AcademicProjectFK		FOREIGN KEY (ProjectID)
												REFERENCES Project(ProjectID)
												ON DELETE CASCADE
);

/*Test queries*/
INSERT INTO Academic (ProjectID, TopicDescription) 
Values	(1, "Explores the various applications of machine learning using real world scenarios."),
		(2, "Delves into education and its recent changes in light of AI advancements."),
        (3, "Explores gameifying business practices using models that games use for players.");

SELECT Project.ProjectName, Academic.TopicDescription
FROM Academic JOIN Project
WHERE Academic.ProjectID = Project.ProjectID;

/*A personal project needs all the values to exist, so not null*/
CREATE TABLE Personal (
	ProjectID					INT				NOT NULL,
    TopicDescription			TEXT			NOT NULL,
    
    CONSTRAINT			ProjectPersonalPK		PRIMARY KEY (ProjectID),
    CONSTRAINT			PersonalProjectFK		FOREIGN KEY (ProjectID)
												REFERENCES Project(ProjectID)
												ON DELETE CASCADE
);

/*Test Queries*/
INSERT INTO Personal (ProjectID, TopicDescription) 
Values	(4, "Dives into Shakespeare and his works and explores how they apply to modern English."),
		(5, "Researches various forms of accessibility in communication and their importance.");

SELECT DISTINCT Project.ProjectName, Personal.TopicDescription, Faculty.FacultyName
FROM Personal JOIN Project JOIN Faculty
WHERE Personal.ProjectID = Project.ProjectID
AND Project.FacultyID = Faculty.FacultyID;

/*A professional project needs all the values to exist, so not null*/
CREATE TABLE Professional (
	ProjectID					INT				NOT NULL,
    TopicDescription			TEXT			NOT NULL,
    
    CONSTRAINT			ProjectProfessionalPK	PRIMARY KEY (ProjectID),
    CONSTRAINT			ProfessionalProjectFK	FOREIGN KEY (ProjectID)
												REFERENCES Project(ProjectID)
												ON DELETE CASCADE
);

/*Test queries*/
INSERT INTO Professional (ProjectID, TopicDescription) 
Values	(6, "Explores vascular sonography and recent technological advancements to the professional industry");

SELECT DISTINCT Project.ProjectName, Professional.TopicDescription, Student.StudentName
FROM Professional JOIN Project JOIN Faculty JOIN Student
WHERE Professional.ProjectID = Project.ProjectID
AND Project.StudentID = Student.StudentID;


/*Deletion Test query*/
DELETE FROM GradSchool WHERE SchoolID = 3;
SELECT * FROM Faculty WHERE SchoolID = 3;
SELECT * FROM Student WHERE SchoolID = 3;
SELECT * FROM Faculty JOIN Student WHERE Faculty.SchoolID = Student.SchoolID;
SELECT * FROM GradSchool;
SELECT Faculty.FacultyName, Project.ProjectName, Faculty.SchoolID
FROM Project JOIN Faculty WHERE Project.FacultyID = Faculty.FacultyID;