# Online Shop Database（网上购物系统数据库设计）

数据库系统原理课程项目：从需求分析、E-R 建模到 MySQL 8 物理实现。

## 设计思路

- 4 个实体：**客户、供应商、商品、订单**，共 5 张表
- 供应商 : 商品 = **1 : n** —— 不单独建表，商品表用外键 `SID` 指向供应商
- 客户 : 商品 = **m : n** —— 拆分为 `orders`（订单主表）+ `orderdetail`（订单明细，联合主键 `(OID, MID)`）
- 全部表满足 3NF：非主键字段直接依赖主键

## 表结构

| 表 | 说明 |
|---|---|
| `customer` | 客户注册信息及登录名密码 |
| `supplier` | 供应商注册信息 |
| `merchandise` | 商品，外键 `SID` → `supplier` |
| `orders` | 订单整单信息，外键 `CID` → `customer` |
| `orderdetail` | 订单明细（数量、金额），联合主键 `(OID, MID)` |

## 快速开始

```bash
mysql -u root -p < sql/schema.sql
```

脚本会创建 `onlineshop` 数据库，可直接在 MySQL 8 中执行。

## Roadmap

- [ ] REST 接口（注册 / 下单 / 查询）
- [x] 下单扣库存存储过程（事务 + 行级锁防超卖）
- [ ] 测试数据与分析查询

## 存储过程：`place_order`

`sql/procedures.sql` 实现下单业务，已在 MySQL 8 实测通过：

```sql
CALL place_order(客户CID, 商品MID, 数量, @oid, @msg);
SELECT @oid, @msg;
```

要点：

1. `START TRANSACTION` 包住"插订单 → 插明细 → 扣库存"三步，任何异常整体回滚（`EXIT HANDLER`），不会留下半个订单
2. 读库存用 `SELECT ... FOR UPDATE` 行级锁，并发下单时后来的事务排队等待，**不会超卖**
3. 库存不足或商品不存在时主动回滚并返回明确信息，不写脏数据

实测结果：库存 10、买 2 件 → 成功、库存变 8；再买 99 件 → 拒绝、库存不变。
