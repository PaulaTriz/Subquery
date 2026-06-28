CREATE DATABASE ListaSubquery;

USE ListaSubquery;

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(30),
    LastName VARCHAR(30),
    Country VARCHAR(30),
    City VARCHAR(30)
);

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(50),
    Country VARCHAR(30),
    City VARCHAR(30)
);

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(40)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    SupplierID INT,
    CategoryID INT,
    Price DECIMAL(10,2),
    Unit VARCHAR(30),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FirstName VARCHAR(30),
    LastName VARCHAR(30),
    BirthDate DATE
);

CREATE TABLE Shippers (
    ShipperID INT PRIMARY KEY,
    ShipperName VARCHAR(40),
    Phone VARCHAR(20)
);


CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    EmployeeID INT,
    ShipperID INT,
    OrderDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    FOREIGN KEY (ShipperID) REFERENCES Shippers(ShipperID)
);

CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Customers VALUES
(1,'Paula','Rodrigues','Brazil','São Paulo'),
(2,'João','Silva','Brazil','Campinas'),
(3,'Maria','Souza','USA','Miami'),
(4,'Carlos','Lima','UK','London'),
(5,'Ana','Costa','USA','Boston');

INSERT INTO Suppliers VALUES
(1,'Tech Ltd','USA','New York'),
(2,'Food SA','UK','London'),
(3,'Brasil Foods','Brazil','São Paulo'),
(4,'Ocean Ltd','USA','Miami'),
(5,'Global Market','Canada','Toronto');

INSERT INTO Categories VALUES
(1,'Beverages'),
(2,'Seafood'),
(3,'Condiments'),
(4,'Fruits'),
(5,'Snacks');

INSERT INTO Products VALUES
(1,'Coffee',3,1,20,'Box'),
(2,'Fish',4,2,90,'Kg'),
(3,'Ketchup',2,3,15,'Bottle'),
(4,'Apple',5,4,12,'Kg'),
(5,'Cookies',1,5,18,'Pack');

INSERT INTO Employees VALUES
(1,'Lucas','Oliveira','1990-05-10'),
(2,'Marcos','Silva','1988-08-15'),
(3,'Fernanda','Costa','1995-01-20'),
(4,'Julia','Lopes','1998-09-01'),
(5,'Pedro','Souza','1992-12-12');

INSERT INTO Shippers VALUES
(1,'Correios','11111111'),
(2,'FedEx','22222222'),
(3,'DHL','33333333');

INSERT INTO Orders VALUES
(1,1,1,1,'1996-01-10'),
(2,2,2,2,'1996-03-15'),
(3,3,3,3,'1997-04-20'),
(4,4,1,2,'1997-06-25'),
(5,5,5,1,'1998-08-30');

INSERT INTO OrderDetails VALUES
(1,1,1,5),
(2,1,2,10),
(3,2,3,8),
(4,3,4,15),
(5,4,5,12),
(6,5,2,20);

-- 1
SELECT ProductName, Price
FROM Products
WHERE Price >
(
SELECT AVG(Price)
FROM Products
)
LIMIT 15;

-- 2
SELECT CONCAT(LastName,' ',FirstName) AS Funcionario
FROM Employees
WHERE BirthDate <
(
SELECT MAX(BirthDate)
FROM Employees
)
LIMIT 5;

-- 3
SELECT ProductName,
Price,
Price*3 AS PrecoTriplicado
FROM Products
LIMIT 10;

-- 4
SELECT CONCAT(FirstName,' - ',Country) AS Cliente
FROM Customers
WHERE Country =
(
SELECT Country
FROM Suppliers
WHERE SupplierID = 1
);

-- 5
SELECT ProductName,
Price*10 AS ValorCalculado
FROM Products
WHERE Price <
(
SELECT MAX(Price)
FROM Products
)
LIMIT 12;

-- 6
SELECT
FirstName,
LastName,
CONCAT('Última compra: ',
(
SELECT MAX(OrderDate)
FROM Orders
WHERE Orders.CustomerID = Customers.CustomerID
)) AS Compra
FROM Customers
LIMIT 8;

-- 7
SELECT OrderDetailID,
Quantity
FROM OrderDetails
WHERE Quantity =
(
SELECT MAX(Quantity)
FROM OrderDetails
)
LIMIT 5;

-- 8
SELECT CONCAT(ShipperName,' - ',Phone)
FROM Shippers
WHERE ShipperID IN
(
SELECT ShipperID
FROM Orders
)
LIMIT 3;

-- 9
SELECT ProductName,
NovoPreco
FROM
(
SELECT ProductName,
Price*0.80 AS NovoPreco
FROM Products
) AS Desconto
WHERE NovoPreco > 50
LIMIT 10;

-- 10
SELECT CONCAT(ProductName,' - ',Unit)
FROM Products
WHERE SupplierID =
(
SELECT SupplierID
FROM Suppliers
WHERE City='London'
);

-- 11
SELECT EmployeeID,
COUNT(*) AS Total
FROM Orders
GROUP BY EmployeeID
HAVING COUNT(*) >
(
SELECT COUNT(*)
FROM Orders
WHERE OrderID=1
);

-- 12
SELECT City,
COUNT(*) AS Total
FROM Customers
WHERE City IN
(
SELECT City
FROM Suppliers
)
GROUP BY City
LIMIT 5;

-- 13
SELECT ProductID,
COUNT(*) AS Vendas
FROM OrderDetails
WHERE ProductID IN
(
SELECT ProductID
FROM Products
WHERE CategoryID =
(
SELECT CategoryID
FROM Categories
WHERE CategoryName='Beverages'
)
)
GROUP BY ProductID;

-- 14
SELECT OrderID,
SUM(Quantity) AS Total
FROM OrderDetails
GROUP BY OrderID
HAVING SUM(Quantity) > 50;

-- 15
SELECT CategoryName,
COUNT(*) AS Produtos
FROM Categories
JOIN Products
ON Categories.CategoryID=Products.CategoryID
WHERE Price >
(
SELECT AVG(Price)
FROM Products
)
GROUP BY CategoryName;

-- 16
SELECT ShipperID,
COUNT(*) AS Total
FROM Orders
WHERE EXISTS
(
SELECT *
FROM Orders O
WHERE O.OrderID=Orders.OrderID
AND YEAR(O.OrderDate)=1996
)
GROUP BY ShipperID;

-- 17
SELECT SupplierID,
COUNT(*) AS Produtos
FROM Products
WHERE SupplierID IN
(
SELECT SupplierID
FROM Suppliers
WHERE Country IN
(
SELECT Country
FROM Customers
)
)
GROUP BY SupplierID
LIMIT 10;

SELECT Country,
COUNT(*) AS TotalClientes,
(
SELECT COUNT(*)
FROM Orders
WHERE Orders.CustomerID = Customers.CustomerID
) AS TotalPedidos
FROM Customers
GROUP BY Country;

-- 19
SELECT ProductID,
SUM(Quantity) AS TotalQuantidade
FROM OrderDetails
WHERE ProductID IN
(
SELECT ProductID
FROM Products
WHERE Price > 20
)
GROUP BY ProductID
LIMIT 5;

-- 20
SELECT City
FROM
(
SELECT CustomerID, City
FROM Customers
WHERE CustomerID IN
(
SELECT CustomerID
FROM Orders
GROUP BY CustomerID
HAVING COUNT(*) > 3
)
) AS ClientesPedidos;

-- 21
SELECT EmployeeID,
COUNT(*) AS TotalPedidos
FROM Orders
GROUP BY EmployeeID
HAVING COUNT(*) >
(
SELECT AVG(Total)
FROM
(
SELECT COUNT(*) AS Total
FROM Orders
GROUP BY EmployeeID
) AS MediaPedidos
);

-- 22
SELECT CategoryID,
COUNT(*) AS TotalProdutos
FROM Products
GROUP BY CategoryID
HAVING AVG(Price) >
(
SELECT AVG(Price)
FROM Products
);

-- 23
SELECT Country,
COUNT(*) AS TotalClientes
FROM Customers
GROUP BY Country
HAVING COUNT(*) =
(
SELECT COUNT(*)
FROM Customers
WHERE Country='USA'
);

-- 24
SELECT OrderID,
SUM(Quantity) AS QuantidadeTotal
FROM OrderDetails
GROUP BY OrderID
HAVING SUM(Quantity) <
(
SELECT MAX(Quantidade)
FROM
(
SELECT SUM(Quantity) AS Quantidade
FROM OrderDetails
GROUP BY OrderID
) AS Tabela
);

-- 25
SELECT SupplierID,
COUNT(*) AS TotalProdutos
FROM Products
GROUP BY SupplierID
HAVING COUNT(*) >
ALL
(
SELECT COUNT(*)
FROM Products
GROUP BY SupplierID
);

-- 26
SELECT CustomerID,
COUNT(*) AS TotalPedidos
FROM Orders
GROUP BY CustomerID
HAVING COUNT(*) >
(
SELECT COUNT(*)
FROM Orders
WHERE CustomerID = 1
)
LIMIT 5;

-- 27
SELECT CategoryID,
MAX(Price) AS MaiorPreco
FROM Products
GROUP BY CategoryID
HAVING MAX(Price) < 100;

-- 28
SELECT EmployeeID,
COUNT(*) AS TotalPedidos
FROM Orders
GROUP BY EmployeeID
HAVING EXISTS
(
SELECT *
FROM Orders
WHERE YEAR(OrderDate)=1996
);

-- 29
SELECT ProductID,
SUM(Quantity) AS TotalVendido
FROM OrderDetails
GROUP BY ProductID
HAVING SUM(Quantity) >
(
SELECT SUM(Quantity)
FROM OrderDetails
WHERE ProductID=1
);

-- 30
SELECT SupplierID,
COUNT(*) AS TotalProdutos
FROM Products
GROUP BY SupplierID
HAVING COUNT(*) =
(
SELECT COUNT(*)
FROM Shippers
);

-- 31
CREATE TABLE Produtos_FornecedoresEUA AS
SELECT *
FROM Products
WHERE SupplierID IN
(
SELECT SupplierID
FROM Suppliers
WHERE Country='USA'
);

-- 32
CREATE TABLE Clientes_Compradores AS
SELECT *
FROM Customers
WHERE CustomerID IN
(
SELECT CustomerID
FROM Orders
);

-- 33
CREATE TABLE Produtos_AcimaMedia AS
SELECT ProductName,
Price
FROM Products
WHERE Price >
(
SELECT AVG(Price)
FROM Products
);

-- 34
CREATE TABLE Equipe_Londres AS
SELECT CONCAT(FirstName,' ',LastName) AS Nome
FROM Employees
WHERE EXISTS
(
SELECT *
FROM Customers
WHERE City='London'
);

CREATE TABLE Encomendas_Volumosas AS
SELECT OrderID,
SUM(Quantity) AS TotalQuantidade
FROM OrderDetails
GROUP BY OrderID
HAVING SUM(Quantity) > 100;

-- 36
CREATE TABLE Ultimas_Encomendas AS
SELECT *
FROM Orders O
WHERE OrderDate =
(
SELECT MAX(OrderDate)
FROM Orders
WHERE CustomerID = O.CustomerID
);

-- 37
CREATE TABLE Categorias_Sem_Produtos AS
SELECT *
FROM Categories
WHERE CategoryID NOT IN
(
SELECT CategoryID
FROM Products
);

-- 38
CREATE TABLE Super_Clientes AS
SELECT *
FROM Customers
WHERE CustomerID >
ALL
(
SELECT EmployeeID
FROM Employees
);

-- 39
CREATE TABLE Auditoria AS
SELECT
ProductName,
Price,
(
SELECT COUNT(*)
FROM Products
) AS TotalProdutos
FROM Products;

-- 40
CREATE TABLE Logistica_Ativa AS
SELECT *
FROM Shippers
WHERE ShipperID IN
(
SELECT ShipperID
FROM Orders
);

-- 41
SELECT
CONCAT(FirstName,' ',LastName) AS Cliente,
City,
COUNT(OrderID) AS TotalPedidos
FROM Customers
JOIN Orders
ON Customers.CustomerID = Orders.CustomerID
GROUP BY Customers.CustomerID, FirstName, LastName, City
HAVING COUNT(OrderID) >
(
SELECT AVG(Total)
FROM
(
SELECT COUNT(*) AS Total
FROM Orders
GROUP BY CustomerID
) AS MediaPedidos
)
LIMIT 5;

-- 42
CREATE TABLE Relatorio_Precos AS
SELECT
ProductName,
Price,
Price -
(
SELECT AVG(Price)
FROM Products
) AS DiferencaMedia
FROM Products
LIMIT 20;

-- 43
SELECT
CONCAT('Categoria: ',CategoryName) AS Categoria,
COUNT(ProductID) AS TotalProdutos
FROM Categories
JOIN Products
ON Categories.CategoryID = Products.CategoryID
GROUP BY Categories.CategoryID, CategoryName
HAVING COUNT(ProductID) >
(
SELECT COUNT(*)
FROM Products
WHERE Price > 50
);

-- 44
CREATE TABLE Funcionarios_Destaque AS
SELECT
EmployeeID,
COUNT(OrderID) AS TotalPedidos
FROM Orders
GROUP BY EmployeeID
HAVING EmployeeID <> 3;

-- 45
SELECT
ProductName,
Price,
Price*Quantity AS EstoquePendente,
CONCAT(ProductName,' - Ação Necessária') AS Texto
FROM Products
JOIN OrderDetails
ON Products.ProductID = OrderDetails.ProductID
LIMIT 10;

-- 46
SELECT
SupplierID,
COUNT(ProductID) AS TotalProdutos
FROM Products
WHERE CategoryID =
(
SELECT CategoryID
FROM Categories
WHERE CategoryName='Condiments'
)
GROUP BY SupplierID
HAVING COUNT(ProductID) > 1;

-- 47
SELECT
ProductName,
Price*1.05 AS NovoPreco,
CONCAT('Novo Preço: ',Price*1.05) AS Resultado
FROM Products
WHERE SupplierID IN
(
SELECT SupplierID
FROM Suppliers
WHERE Country='USA'
)
LIMIT 15;

-- 48
CREATE TABLE Estatistica_Cidades AS
SELECT
City,
COUNT(*) AS TotalClientes
FROM Customers
GROUP BY City;

-- 49
SELECT
CONCAT(OrderDate,' - Total') AS Relatorio,
SUM(Quantity) AS TotalVendas
FROM Orders
JOIN OrderDetails
ON Orders.OrderID = OrderDetails.OrderID
GROUP BY OrderDate
HAVING SUM(Quantity) >
(
SELECT SUM(Quantity)
FROM OrderDetails
WHERE OrderID = 1
)
LIMIT 3;

-- 50
CREATE TABLE Relatorio_Diretorio AS
SELECT
CONCAT(FirstName,' ',LastName) AS Funcionario,
COUNT(DISTINCT ProductID) AS ProdutosVendidos
FROM Employees
JOIN Orders
ON Employees.EmployeeID = Orders.EmployeeID
JOIN OrderDetails
ON Orders.OrderID = OrderDetails.OrderID
WHERE CustomerID IN
(
SELECT CustomerID
FROM Customers
WHERE Country='USA'
)
GROUP BY Employees.EmployeeID, FirstName, LastName;