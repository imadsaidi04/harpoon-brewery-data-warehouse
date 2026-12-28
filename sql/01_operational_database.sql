/* 01 - Operational database (harpoon_brewery)
   Creates 7 tables and loads the sample data.
   WARNING: drops harpoon_brewery and harpoon_dw first, so it can be run again.

   Beer and brewery names are real. Customers, employees, transactions, orders
   and batches are sample data made for a class. Some customer names match real
   businesses, but every sale here is invented.

   Sales reps connect to Customer (sales_rep_id), because each business
   account has one assigned rep. */

DROP DATABASE IF EXISTS harpoon_dw;
DROP DATABASE IF EXISTS harpoon_brewery;
CREATE DATABASE harpoon_brewery;
USE harpoon_brewery;

/* Tables */
CREATE TABLE Brewery(
brewery_id varchar(10) PRIMARY KEY,
brewery_name varchar(20) NOT NULL,
address varchar(30) NOT NULL,
city varchar(20) NOT NULL,
state char(2) NOT NULL,
phone char(10) NOT NULL);

CREATE TABLE Beer(
beer_id varchar(10) PRIMARY KEY,
beer_name varchar(30) NOT NULL,
style varchar(40) NOT NULL,
abv decimal(3,1) NOT NULL,
price_per_case decimal(8,2) NOT NULL,
season varchar(10) NOT NULL
);

CREATE TABLE Employee(
employee_id varchar(10) PRIMARY KEY,
first_name varchar(20) NOT NULL,
last_name varchar(20) NOT NULL,
job_title varchar(30) NOT NULL,
hire_date date NOT NULL,
salary decimal(10,2) NOT NULL,
brewery_id varchar(10) NOT NULL,
    FOREIGN KEY (brewery_id) REFERENCES Brewery(brewery_id)
    );

/* Customer: each B2B account has one assigned Sales Rep */
CREATE TABLE Customer(
customer_id varchar(10) PRIMARY KEY,
customer_name varchar(50) NOT NULL,
customer_type varchar(20) NOT NULL,
contact_name varchar(30) NOT NULL,
phone char(10) NOT NULL,
city varchar(30) NOT NULL,
state char(2) NOT NULL,
sales_rep_id varchar(10) NOT NULL,          /* the account's Sales Rep */
    FOREIGN KEY (sales_rep_id) REFERENCES Employee(employee_id)
    );

CREATE TABLE Batch(
batch_id varchar(10) PRIMARY KEY,
beer_id varchar(10) NOT NULL,
brewery_id varchar(10) NOT NULL,
brew_date date NOT NULL,
barrels int NOT NULL,
    FOREIGN KEY (beer_id) REFERENCES Beer(beer_id),
    FOREIGN KEY (brewery_id) REFERENCES Brewery(brewery_id)
    );

/* Transaction: employee_id removed - the rep comes from the Customer */
CREATE TABLE Transaction(
transaction_id varchar(10) PRIMARY KEY,
customer_id varchar(10) NOT NULL,
brewery_id varchar(10) NOT NULL,              /* brewery the order ships from */
transaction_date date NOT NULL,
ship_date date NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (brewery_id) REFERENCES Brewery(brewery_id)
    );

CREATE TABLE Orders(
transaction_id varchar(10) NOT NULL,
beer_id varchar(10) NOT NULL,
quantity int NOT NULL,
PRIMARY KEY (transaction_id, beer_id),
    FOREIGN KEY (transaction_id) REFERENCES Transaction(transaction_id),
    FOREIGN KEY (beer_id) REFERENCES Beer(beer_id)
    );


/* Sample Data */
INSERT INTO Brewery VALUES
('BR001', 'Boston', '306 Northern Ave', 'Boston', 'MA', '6175749551'),
('BR002', 'Windsor', '336 Ruth Carney Dr', 'Windsor', 'VT', '8026745491');
SELECT * FROM Brewery;

INSERT INTO Beer VALUES
('B001', 'Harpoon IPA', 'American IPA', 5.9, 35.98, 'Year-Round'),
('B002', 'Harpoon Winter Warmer', 'Spiced Winter Ale', 6.0, 69.99, 'Winter'),
('B003', 'Harpoon UFO White', 'Unfiltered Witbier / Wheat Ale', 4.8, 69.99, 'Year-Round'),
('B004', 'Harpoon Flannel Friday', 'Hoppy American Amber / Red Ale', 5.7, 45.99, 'Fall'),
('B005', 'Harpoon Rec. League', 'Low-Calorie Hazy Pale Ale', 4.0, 39.99, 'Year-Round'),
('B006', 'Harpoon Octoberfest', 'Marzen', 5.5, 38.99, 'Fall'),
('B007', 'Harpoon Juicer', 'Hazy IPA', 5.9, 41.99, 'Year-Round'),
('B008', 'Camp Wannamango', 'Mango Pale Ale', 5.0, 37.99, 'Summer');
SELECT * FROM Beer;

INSERT INTO Employee VALUES
('E001', 'Mike', 'Wozaski', 'Head Brewer', '2016-10-21', 103817.0, 'BR001'),
('E002', 'Sarah', 'Mitchell', 'Assistant Brewer', '2021-09-15', 65000.0, 'BR001'),
('E003', 'James', 'Anderson', 'Brewery Manager', '2015-08-12', 92500.0, 'BR002'),
('E004', 'Emily', 'Carter', 'Quality Control Specialist', '2019-07-23', 72400.0, 'BR002'),
('E005', 'Daniel', 'Nguyen', 'Packaging Technician', '2022-11-05', 48750.0, 'BR002'),
('E006', 'Kevin', 'Murphy', 'Sales Rep', '2018-03-12', 58000.0, 'BR001'),
('E007', 'Aisha', 'Johnson', 'Sales Rep', '2020-01-20', 56000.0, 'BR001'),
('E008', 'Priya', 'Patel', 'Sales Rep', '2019-05-28', 57000.0, 'BR002'),
('E009', 'Ryan', 'Kelly', 'Sales Rep', '2023-08-21', 52000.0, 'BR002');
SELECT * FROM Employee;

/* Customer: each account's assigned Sales Rep is the last column
   (Boston reps E006 Kevin, E007 Aisha; Windsor reps E008 Priya, E009 Ryan) */
INSERT INTO Customer VALUES
('C001', 'Atlantic Beverage Distributors', 'Distributor', 'Mike Doherty', '6175550101', 'Everett', 'MA', 'E007'),
('C002', 'Craft Brewers Guild', 'Distributor', 'Lisa Moreno', '7815550144', 'Braintree', 'MA', 'E006'),
('C003', 'Farrell Distributing', 'Distributor', 'Anne Lacasse', '8025550122', 'Burlington', 'VT', 'E009'),
('C004', 'Pine State Beverage', 'Distributor', 'Ben Hatch', '2075550133', 'Augusta', 'ME', 'E008'),
('C005', 'Seaport Tavern', 'Bar', 'Maya Lin', '1234567890', 'Boston', 'MA', 'E007'),
('C006', 'The Green Dragon', 'Bar', 'David Budwick', '1111111111', 'Boston', 'MA', 'E006'),
('C007', 'Fenway Grill', 'Restaurant', 'James Belle', '5461113000', 'Boston', 'MA', 'E006'),
('C008', 'Revere Liquors', 'Store', 'Will Power', '8576661230', 'Revere', 'MA', 'E007'),
('C009', 'Hanover Inn Pub', 'Restaurant', 'Dennis Bluetooth', '1234567777', 'Hanover', 'NH', 'E009'),
('C010', 'Burlington Beer Shop', 'Store', 'Erin Garcia', '8025550145', 'Burlington', 'VT', 'E008'),
('C011', 'Quincy Sports Bar', 'Bar', 'Rosa Martinez', '6175550158', 'Quincy', 'MA', 'E006'),
('C012', 'Windsor Market', 'Store', 'Tom Sullivan', '8025550177', 'Windsor', 'VT', 'E008');
SELECT * FROM Customer;

INSERT INTO Batch VALUES
('BA001', 'B001', 'BR002', '2025-01-09', 80),
('BA002', 'B007', 'BR001', '2025-02-16', 100),
('BA003', 'B001', 'BR001', '2025-03-05', 80),
('BA004', 'B007', 'BR001', '2025-04-15', 100),
('BA005', 'B001', 'BR002', '2025-05-13', 100),
('BA006', 'B007', 'BR001', '2025-06-06', 60),
('BA007', 'B005', 'BR001', '2025-07-01', 60),
('BA008', 'B008', 'BR001', '2025-07-05', 80),
('BA009', 'B001', 'BR001', '2025-07-11', 60),
('BA010', 'B003', 'BR001', '2025-07-13', 150),
('BA011', 'B006', 'BR001', '2025-08-14', 120),
('BA012', 'B004', 'BR002', '2025-09-16', 100),
('BA013', 'B007', 'BR001', '2025-10-26', 100),
('BA014', 'B006', 'BR001', '2025-10-28', 100),
('BA015', 'B001', 'BR001', '2025-11-03', 80),
('BA016', 'B002', 'BR002', '2025-11-07', 120),
('BA017', 'B007', 'BR002', '2025-12-16', 80);
SELECT * FROM Batch;

INSERT INTO Transaction VALUES
('T001', 'C004', 'BR002', '2025-01-05', '2025-01-06'),
('T002', 'C005', 'BR001', '2025-01-06', '2025-01-07'),
('T003', 'C002', 'BR001', '2025-01-12', '2025-01-14'),
('T004', 'C012', 'BR002', '2025-01-27', '2025-01-28'),
('T005', 'C003', 'BR002', '2025-02-09', '2025-02-12'),
('T006', 'C005', 'BR001', '2025-02-24', '2025-02-28'),
('T007', 'C007', 'BR001', '2025-02-27', '2025-03-01'),
('T008', 'C012', 'BR002', '2025-03-15', '2025-03-17'),
('T009', 'C001', 'BR001', '2025-03-16', '2025-03-19'),
('T010', 'C006', 'BR001', '2025-03-21', '2025-03-24'),
('T011', 'C010', 'BR002', '2025-03-28', '2025-03-29'),
('T012', 'C012', 'BR002', '2025-04-01', '2025-04-05'),
('T013', 'C003', 'BR002', '2025-04-22', '2025-04-23'),
('T014', 'C006', 'BR001', '2025-04-22', '2025-04-24'),
('T015', 'C011', 'BR001', '2025-04-23', '2025-04-24'),
('T016', 'C003', 'BR002', '2025-05-05', '2025-05-08'),
('T017', 'C008', 'BR001', '2025-05-08', '2025-05-10'),
('T018', 'C010', 'BR002', '2025-05-15', '2025-05-19'),
('T019', 'C003', 'BR002', '2025-05-25', '2025-05-27'),
('T020', 'C002', 'BR001', '2025-05-26', '2025-05-29'),
('T021', 'C003', 'BR002', '2025-06-04', '2025-06-06'),
('T022', 'C004', 'BR002', '2025-06-05', '2025-06-09'),
('T023', 'C012', 'BR002', '2025-06-15', '2025-06-18'),
('T024', 'C003', 'BR002', '2025-06-21', '2025-06-24'),
('T025', 'C007', 'BR001', '2025-06-23', '2025-06-24'),
('T026', 'C010', 'BR002', '2025-06-24', '2025-06-28'),
('T027', 'C005', 'BR001', '2025-07-01', '2025-07-04'),
('T028', 'C009', 'BR002', '2025-07-02', '2025-07-03'),
('T029', 'C004', 'BR002', '2025-07-13', '2025-07-15'),
('T030', 'C001', 'BR001', '2025-07-19', '2025-07-21'),
('T031', 'C006', 'BR001', '2025-07-19', '2025-07-20'),
('T032', 'C002', 'BR001', '2025-07-26', '2025-07-30'),
('T033', 'C006', 'BR001', '2025-07-27', '2025-07-30'),
('T034', 'C010', 'BR002', '2025-08-10', '2025-08-11'),
('T035', 'C001', 'BR001', '2025-08-12', '2025-08-14'),
('T036', 'C001', 'BR001', '2025-08-17', '2025-08-21'),
('T037', 'C011', 'BR001', '2025-08-17', '2025-08-21'),
('T038', 'C004', 'BR002', '2025-08-21', '2025-08-23'),
('T039', 'C004', 'BR002', '2025-08-22', '2025-08-26'),
('T040', 'C007', 'BR001', '2025-08-23', '2025-08-24'),
('T041', 'C010', 'BR002', '2025-09-01', '2025-09-05'),
('T042', 'C012', 'BR002', '2025-09-14', '2025-09-17'),
('T043', 'C002', 'BR001', '2025-09-16', '2025-09-20'),
('T044', 'C004', 'BR002', '2025-09-17', '2025-09-21'),
('T045', 'C005', 'BR001', '2025-09-25', '2025-09-29'),
('T046', 'C002', 'BR001', '2025-09-25', '2025-09-29'),
('T047', 'C003', 'BR002', '2025-10-04', '2025-10-06'),
('T048', 'C005', 'BR001', '2025-10-09', '2025-10-10'),
('T049', 'C005', 'BR001', '2025-10-15', '2025-10-19'),
('T050', 'C002', 'BR001', '2025-10-16', '2025-10-19'),
('T051', 'C002', 'BR001', '2025-10-18', '2025-10-19'),
('T052', 'C008', 'BR001', '2025-11-07', '2025-11-08'),
('T053', 'C012', 'BR002', '2025-11-12', '2025-11-13'),
('T054', 'C001', 'BR001', '2025-11-14', '2025-11-18'),
('T055', 'C001', 'BR001', '2025-11-18', '2025-11-19'),
('T056', 'C010', 'BR002', '2025-12-06', '2025-12-10'),
('T057', 'C002', 'BR001', '2025-12-09', '2025-12-11'),
('T058', 'C003', 'BR002', '2025-12-16', '2025-12-20'),
('T059', 'C003', 'BR002', '2025-12-19', '2025-12-22'),
('T060', 'C001', 'BR001', '2025-12-23', '2025-12-26');
SELECT * FROM Transaction;

INSERT INTO Orders VALUES
('T001', 'B003', 41),
('T001', 'B007', 39),
('T001', 'B005', 33),
('T002', 'B003', 2),
('T002', 'B001', 5),
('T003', 'B002', 21),
('T003', 'B005', 20),
('T003', 'B001', 48),
('T004', 'B002', 3),
('T004', 'B005', 12),
('T005', 'B005', 32),
('T005', 'B001', 65),
('T005', 'B002', 27),
('T006', 'B005', 4),
('T006', 'B002', 3),
('T007', 'B007', 11),
('T007', 'B005', 2),
('T007', 'B003', 7),
('T008', 'B007', 12),
('T008', 'B001', 25),
('T008', 'B005', 10),
('T009', 'B003', 24),
('T009', 'B001', 100),
('T010', 'B001', 8),
('T010', 'B003', 6),
('T010', 'B005', 3),
('T011', 'B001', 23),
('T011', 'B003', 11),
('T011', 'B005', 9),
('T012', 'B003', 12),
('T012', 'B005', 12),
('T012', 'B007', 15),
('T013', 'B007', 28),
('T013', 'B001', 88),
('T014', 'B003', 2),
('T015', 'B005', 2),
('T015', 'B001', 8),
('T015', 'B007', 7),
('T016', 'B001', 78),
('T016', 'B005', 28),
('T016', 'B003', 31),
('T017', 'B007', 15),
('T017', 'B001', 20),
('T018', 'B007', 13),
('T019', 'B001', 57),
('T019', 'B008', 32),
('T019', 'B005', 19),
('T020', 'B008', 49),
('T020', 'B005', 38),
('T020', 'B001', 70),
('T021', 'B003', 28),
('T021', 'B007', 73),
('T021', 'B008', 34),
('T022', 'B001', 62),
('T022', 'B007', 36),
('T022', 'B005', 48),
('T023', 'B003', 5),
('T024', 'B003', 24),
('T024', 'B007', 39),
('T025', 'B007', 4),
('T025', 'B001', 8),
('T025', 'B008', 2),
('T026', 'B001', 8),
('T026', 'B003', 12),
('T027', 'B008', 5),
('T027', 'B001', 12),
('T027', 'B003', 2),
('T028', 'B008', 2),
('T028', 'B001', 10),
('T029', 'B005', 22),
('T029', 'B001', 98),
('T030', 'B003', 48),
('T030', 'B008', 24),
('T031', 'B008', 7),
('T031', 'B007', 5),
('T032', 'B007', 28),
('T032', 'B003', 39),
('T032', 'B001', 73),
('T033', 'B003', 2),
('T033', 'B005', 2),
('T033', 'B008', 7),
('T034', 'B004', 10),
('T034', 'B001', 18),
('T034', 'B003', 4),
('T035', 'B006', 37),
('T035', 'B005', 28),
('T035', 'B007', 49),
('T036', 'B003', 46),
('T036', 'B004', 36),
('T036', 'B008', 37),
('T037', 'B005', 6),
('T037', 'B001', 12),
('T038', 'B003', 35),
('T038', 'B008', 36),
('T039', 'B007', 49),
('T039', 'B005', 35),
('T040', 'B008', 6),
('T040', 'B004', 1),
('T041', 'B007', 17),
('T041', 'B004', 5),
('T041', 'B003', 8),
('T042', 'B004', 4),
('T043', 'B005', 24),
('T043', 'B004', 13),
('T044', 'B006', 38),
('T044', 'B003', 26),
('T044', 'B007', 31),
('T045', 'B003', 4),
('T045', 'B001', 8),
('T045', 'B007', 7),
('T046', 'B003', 48),
('T046', 'B007', 37),
('T047', 'B001', 33),
('T047', 'B005', 48),
('T048', 'B003', 2),
('T048', 'B004', 3),
('T048', 'B005', 4),
('T049', 'B004', 3),
('T050', 'B006', 40),
('T050', 'B005', 38),
('T051', 'B001', 57),
('T051', 'B003', 33),
('T052', 'B001', 15),
('T053', 'B002', 5),
('T053', 'B005', 8),
('T053', 'B003', 8),
('T054', 'B001', 65),
('T054', 'B005', 22),
('T055', 'B003', 21),
('T055', 'B005', 23),
('T055', 'B007', 48),
('T056', 'B003', 12),
('T056', 'B002', 10),
('T057', 'B005', 42),
('T057', 'B001', 88),
('T057', 'B002', 16),
('T058', 'B005', 18),
('T058', 'B007', 47),
('T059', 'B001', 60),
('T059', 'B005', 33),
('T059', 'B003', 36),
('T060', 'B007', 27),
('T060', 'B003', 18),
('T060', 'B001', 38);
SELECT * FROM Orders;
