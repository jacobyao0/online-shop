-- 网上购物系统数据库建库建表脚本
-- 课程：数据库系统原理课程设计  学号：2620148103  姓名：姚杰元
-- 环境：MySQL 8.0.16+（与实验14一致），存储引擎 InnoDB，字符集 utf8

DROP DATABASE IF EXISTS onlineshop;
CREATE DATABASE onlineshop DEFAULT CHARSET utf8;
USE onlineshop;

-- 客户表：存储客户注册登记的基本情况及登录所用的注册名和密码
CREATE TABLE customer (
  CID      INT AUTO_INCREMENT PRIMARY KEY,
  Cname    VARCHAR(50)  NOT NULL,
  Csex     CHAR(2),
  Caddress VARCHAR(100),
  Czip     CHAR(6),
  Ctel     VARCHAR(11)  NOT NULL,
  Cuser    VARCHAR(30)  NOT NULL,
  Cpwd     VARCHAR(30)  NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=100001 DEFAULT CHARSET=utf8;

-- 供应商表：存储供应商注册登记的基本情况及登录所用的注册名和密码
CREATE TABLE supplier (
  SID      INT AUTO_INCREMENT PRIMARY KEY,
  Sname    VARCHAR(50)  NOT NULL,
  Sdesc    VARCHAR(500),
  Sregtime DATETIME     NOT NULL,
  Saddress VARCHAR(100),
  Szip     CHAR(6),
  Stel     VARCHAR(11)  NOT NULL,
  Semail   VARCHAR(50),
  Suser    VARCHAR(30)  NOT NULL,
  Spwd     VARCHAR(30)  NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=10001 DEFAULT CHARSET=utf8;

-- 商品表：一种商品只能由一个供应商提供（SID 为外键）
CREATE TABLE merchandise (
  MID         INT AUTO_INCREMENT PRIMARY KEY,
  Mname       VARCHAR(50) NOT NULL,
  Mtype       VARCHAR(50) NOT NULL,
  Mbrand      VARCHAR(50),
  Unit_price  DECIMAL(10,2),
  Storage     INT,
  description VARCHAR(8000),
  SID         INT,
  FOREIGN KEY (SID) REFERENCES supplier(SID)
) ENGINE=InnoDB AUTO_INCREMENT=100001 DEFAULT CHARSET=utf8;

-- 订单表：存储客户订单的整单信息，订单号由系统自动生成
CREATE TABLE orders (
  OID    INT AUTO_INCREMENT PRIMARY KEY,
  CID    INT NOT NULL,
  Odate  DATETIME NOT NULL,
  Omoney DECIMAL(10,2) DEFAULT 0,
  FOREIGN KEY (CID) REFERENCES customer(CID)
) ENGINE=InnoDB AUTO_INCREMENT=1000001 DEFAULT CHARSET=utf8;

-- 订单明细表：客户与商品 m:n 订购联系分解后的结果表
CREATE TABLE orderdetail (
  OID      INT NOT NULL,
  MID      INT NOT NULL,
  Quantity INT NOT NULL,
  Money    DECIMAL(10,2),
  PRIMARY KEY (OID, MID),
  FOREIGN KEY (OID) REFERENCES orders(OID),
  FOREIGN KEY (MID) REFERENCES merchandise(MID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
