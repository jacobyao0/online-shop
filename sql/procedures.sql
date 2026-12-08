-- 下单扣库存存储过程（事务 + 行级锁防超卖）
-- 用法：CALL place_order(客户CID, 商品MID, 数量, @新订单号, @结果信息);
-- 必须先执行 sql/schema.sql 建库建表

USE onlineshop;

DELIMITER $$

DROP PROCEDURE IF EXISTS place_order $$
CREATE PROCEDURE place_order(
    IN  p_CID      INT,
    IN  p_MID      INT,
    IN  p_quantity INT,
    OUT p_OID      INT,
    OUT p_message  VARCHAR(200)
)
BEGIN
    DECLARE v_price   DECIMAL(10,2);
    DECLARE v_storage INT;
    DECLARE v_total   DECIMAL(10,2);

    -- 任何一步失败就整体回滚，不会留下半个订单
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_OID = NULL;
        SET p_message = '下单失败：发生异常，事务已回滚';
    END;

    START TRANSACTION;

    -- 行级锁：锁定该商品库存行，其他并发下单会在这里排队，防止超卖
    SELECT Unit_price, Storage INTO v_price, v_storage
    FROM merchandise
    WHERE MID = p_MID
    FOR UPDATE;

    -- 商品不存在
    IF v_price IS NULL THEN
        ROLLBACK;
        SET p_OID = NULL;
        SET p_message = '下单失败：商品不存在';
    ELSE
        -- 库存不足
        IF v_storage < p_quantity THEN
            ROLLBACK;
            SET p_OID = NULL;
            SET p_message = CONCAT('下单失败：库存不足（剩余 ', v_storage, '，需要 ', p_quantity, '）');
        ELSE
            SET v_total = v_price * p_quantity;

            -- 1. 写订单主表
            INSERT INTO orders (CID, Odate, Omoney) VALUES (p_CID, NOW(), v_total);
            SET p_OID = LAST_INSERT_ID();

            -- 2. 写订单明细
            INSERT INTO orderdetail (OID, MID, Quantity, Money)
            VALUES (p_OID, p_MID, p_quantity, v_total);

            -- 3. 扣减库存
            UPDATE merchandise
            SET Storage = Storage - p_quantity
            WHERE MID = p_MID;

            COMMIT;
            SET p_message = CONCAT('下单成功：订单号 ', p_OID, '，金额 ', v_total);
        END IF;
    END IF;
END $$

DELIMITER ;

-- 测试示例：
-- 先造点数据：
--   INSERT INTO customer (Cname, Ctel, Cuser, Cpwd) VALUES ('测试客户', '13800000000', 'test', '123456');
--   INSERT INTO supplier (Sname, Sregtime, Stel, Suser, Spwd) VALUES ('测试供应商', NOW(), '13900000000', 'sup', '123456');
--   INSERT INTO merchandise (Mname, Mtype, Unit_price, Storage, SID) VALUES ('机械键盘', '外设', 299.00, 10, 10001);
-- 然后下单：
--   CALL place_order(100001, 100001, 2, @oid, @msg); SELECT @oid, @msg;
-- 库存不足时：
--   CALL place_order(100001, 100001, 99, @oid, @msg); SELECT @oid, @msg;   -- 应提示失败且库存不变
