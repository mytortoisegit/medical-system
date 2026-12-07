-- ===================================================
-- 阶段二：门诊药房闭环 - 增量数据库脚本
-- 适用：已有 init.sql 创建的 medical_system 数据库
-- 内容：患者、处方状态扩展、发药、退药、库存流水、批次库存
-- ===================================================

USE `medical_system`;

-- ==================== 角色扩展 ====================
INSERT IGNORE INTO `sys_role` (`id`, `role_name`, `role_code`, `description`) VALUES
(3, '药师', 'ROLE_pharmacist', '药师，可审方、发药、退药审核'),
(4, '收费员', 'ROLE_cashier', '收费员，可收费、退费'),
(5, '库管员', 'ROLE_storekeeper', '库管员，可入库、盘点、报损'),
(6, '护士', 'ROLE_nurse', '护士，可执行医嘱');

-- ==================== 患者表 ====================
CREATE TABLE IF NOT EXISTS `med_patient` (
    `id`           BIGINT(20)   NOT NULL COMMENT '主键ID',
    `patient_no`   VARCHAR(64)  NOT NULL COMMENT '患者编号',
    `patient_name` VARCHAR(64)  NOT NULL COMMENT '患者姓名',
    `gender`       TINYINT(1)   DEFAULT 0 COMMENT '性别：0未知 1男 2女',
    `age`          INT(11)      DEFAULT NULL COMMENT '年龄',
    `phone`        VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
    `status`       TINYINT(1)   DEFAULT 1 COMMENT '状态：0禁用 1正常',
    `create_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`    VARCHAR(64)  DEFAULT NULL COMMENT '创建人',
    `update_by`    VARCHAR(64)  DEFAULT NULL COMMENT '更新人',
    `del_flag`     TINYINT(1)   DEFAULT 0 COMMENT '逻辑删除',
    `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_patient_no` (`patient_no`),
    KEY `idx_patient_name` (`patient_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='模拟患者表';

-- ==================== 处方表扩展字段 ====================
ALTER TABLE `med_prescription`
    ADD COLUMN `patient_id`       BIGINT(20)   DEFAULT NULL COMMENT '患者ID' AFTER `prescription_no`,
    ADD COLUMN `workflow_status`  VARCHAR(32)  DEFAULT 'DRAFT' COMMENT '处方流程状态' AFTER `audit_status`,
    ADD COLUMN `pay_no`           VARCHAR(64)  DEFAULT NULL COMMENT '支付流水号' AFTER `audit_opinion`,
    ADD COLUMN `pay_time`         DATETIME     DEFAULT NULL COMMENT '收费时间' AFTER `pay_no`,
    ADD COLUMN `dispense_time`    DATETIME     DEFAULT NULL COMMENT '发药时间' AFTER `pay_time`,
    ADD COLUMN `pharmacist_id`    BIGINT(20)   DEFAULT NULL COMMENT '发药药师ID' AFTER `dispense_time`,
    ADD COLUMN `pharmacist_name`  VARCHAR(64)  DEFAULT NULL COMMENT '发药药师姓名' AFTER `pharmacist_id`;

-- 处方流程状态索引
ALTER TABLE `med_prescription`
    ADD KEY `idx_workflow_status` (`workflow_status`),
    ADD KEY `idx_patient_id` (`patient_id`),
    ADD UNIQUE KEY `uk_prescription_pay_no` (`pay_no`);

-- ==================== 处方明细扩展字段 ====================
ALTER TABLE `med_prescription_detail`
    ADD COLUMN `dosage`             VARCHAR(128) DEFAULT NULL COMMENT '用量' AFTER `usage_method`,
    ADD COLUMN `returned_quantity`  INT(11)      DEFAULT 0 COMMENT '已退数量' AFTER `quantity`;

-- ==================== 药品批次库存表 ====================
CREATE TABLE IF NOT EXISTS `med_medicine_batch` (
    `id`              BIGINT(20)    NOT NULL COMMENT '主键ID',
    `medicine_id`     BIGINT(20)    NOT NULL COMMENT '药品ID',
    `batch_no`        VARCHAR(64)   NOT NULL COMMENT '批号',
    `production_date` DATE          DEFAULT NULL COMMENT '生产日期',
    `expire_date`     DATE          NOT NULL COMMENT '有效期至',
    `purchase_price`  DECIMAL(10,2) DEFAULT NULL COMMENT '采购单价',
    `quantity`        INT(11)       NOT NULL DEFAULT 0 COMMENT '批次剩余库存',
    `status`          TINYINT(1)    DEFAULT 1 COMMENT '状态：1正常 2过期 3禁用',
    `create_time`     DATETIME      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`     DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`       VARCHAR(64)   DEFAULT NULL COMMENT '创建人',
    `update_by`       VARCHAR(64)   DEFAULT NULL COMMENT '更新人',
    `del_flag`        TINYINT(1)    DEFAULT 0 COMMENT '逻辑删除',
    `remark`          VARCHAR(512)  DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_medicine_batch` (`medicine_id`, `batch_no`),
    KEY `idx_batch_medicine` (`medicine_id`, `status`),
    KEY `idx_batch_expire` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品批次库存表';

-- ==================== 库存流水表 ====================
CREATE TABLE IF NOT EXISTS `med_stock_flow` (
    `id`              BIGINT(20)    NOT NULL COMMENT '主键ID',
    `flow_no`         VARCHAR(64)   NOT NULL COMMENT '流水号',
    `medicine_id`     BIGINT(20)    NOT NULL COMMENT '药品ID',
    `batch_id`        BIGINT(20)    DEFAULT NULL COMMENT '批次ID',
    `business_type`   VARCHAR(32)   NOT NULL COMMENT '业务类型',
    `business_no`     VARCHAR(64)   DEFAULT NULL COMMENT '业务单号',
    `change_quantity` INT(11)       NOT NULL COMMENT '变动数量（正入负出）',
    `before_quantity` INT(11)       NOT NULL COMMENT '变动前库存',
    `after_quantity`  INT(11)       NOT NULL COMMENT '变动后库存',
    `operator_id`     BIGINT(20)    DEFAULT NULL COMMENT '操作人ID',
    `operator_name`   VARCHAR(64)   DEFAULT NULL COMMENT '操作人姓名',
    `create_time`     DATETIME      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`     DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`       VARCHAR(64)   DEFAULT NULL COMMENT '创建人',
    `update_by`       VARCHAR(64)   DEFAULT NULL COMMENT '更新人',
    `del_flag`        TINYINT(1)    DEFAULT 0 COMMENT '逻辑删除',
    `remark`          VARCHAR(512)  DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_stock_flow_no` (`flow_no`),
    KEY `idx_flow_medicine` (`medicine_id`),
    KEY `idx_flow_batch` (`batch_id'),
    KEY `idx_flow_business_no` (`business_no`),
    KEY `idx_flow_type` (`business_type`),
    KEY `idx_flow_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存流水表';

-- ==================== 发药记录表 ====================
CREATE TABLE IF NOT EXISTS `med_dispense_record` (
    `id`              BIGINT(20)   NOT NULL COMMENT '主键ID',
    `prescription_id` BIGINT(20)   NOT NULL COMMENT '处方ID',
    `prescription_no` VARCHAR(64)  NOT NULL COMMENT '处方编号',
    `dispense_no`     VARCHAR(64)  NOT NULL COMMENT '发药单号',
    `pharmacist_id`   BIGINT(20)   DEFAULT NULL COMMENT '发药药师ID',
    `pharmacist_name` VARCHAR(64)  DEFAULT NULL COMMENT '发药药师姓名',
    `dispense_time`   DATETIME     DEFAULT NULL COMMENT '发药时间',
    `status`          TINYINT(1)   DEFAULT 1 COMMENT '状态：1正常 2已退药',
    `create_time`     DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`     DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`       VARCHAR(64)  DEFAULT NULL COMMENT '创建人',
    `update_by`       VARCHAR(64)  DEFAULT NULL COMMENT '更新人',
    `del_flag`        TINYINT(1)   DEFAULT 0 COMMENT '逻辑删除',
    `remark`          VARCHAR(512) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_dispense_no` (`dispense_no`),
    UNIQUE KEY `uk_dispense_prescription` (`prescription_id`),
    KEY `idx_dispense_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='发药记录表';

-- ==================== 发药明细表 ====================
CREATE TABLE IF NOT EXISTS `med_dispense_item` (
    `id`           BIGINT(20)   NOT NULL COMMENT '主键ID',
    `dispense_id`  BIGINT(20)   NOT NULL COMMENT '发药记录ID',
    `medicine_id`  BIGINT(20)   NOT NULL COMMENT '药品ID',
    `batch_id`     BIGINT(20)   DEFAULT NULL COMMENT '批次ID',
    `quantity`     INT(11)      NOT NULL COMMENT '发药数量',
    `create_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`    VARCHAR(64)  DEFAULT NULL COMMENT '创建人',
    `update_by`    VARCHAR(64)  DEFAULT NULL COMMENT '更新人',
    `del_flag`     TINYINT(1)   DEFAULT 0 COMMENT '逻辑删除',
    `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    KEY `idx_dispense_item_dispense` (`dispense_id`),
    KEY `idx_dispense_item_medicine` (`medicine_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='发药明细表';

-- ==================== 退药记录表 ====================
CREATE TABLE IF NOT EXISTS `med_return_record` (
    `id`            BIGINT(20)   NOT NULL COMMENT '主键ID',
    `return_no`     VARCHAR(64)  NOT NULL COMMENT '退药单号',
    `prescription_id` BIGINT(20) NOT NULL COMMENT '处方ID',
    `dispense_id`   BIGINT(20)   NOT NULL COMMENT '发药记录ID',
    `reason`        VARCHAR(256) DEFAULT NULL COMMENT '退药原因',
    `status`        TINYINT(1)   DEFAULT 0 COMMENT '状态：0待审核 1通过 2驳回',
    `audit_user_id` BIGINT(20)   DEFAULT NULL COMMENT '审核人ID',
    `audit_time`    DATETIME     DEFAULT NULL COMMENT '审核时间',
    `audit_opinion` VARCHAR(256) DEFAULT NULL COMMENT '审核意见',
    `create_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`     VARCHAR(64)  DEFAULT NULL COMMENT '创建人',
    `update_by`     VARCHAR(64)  DEFAULT NULL COMMENT '更新人',
    `del_flag`      TINYINT(1)   DEFAULT 0 COMMENT '逻辑删除',
    `remark`        VARCHAR(512) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_return_no` (`return_no`),
    KEY `idx_return_prescription` (`prescription_id`),
    KEY `idx_return_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退药记录表';

-- ==================== 退药明细表 ====================
CREATE TABLE IF NOT EXISTS `med_return_item` (
    `id`          BIGINT(20)   NOT NULL COMMENT '主键ID',
    `return_id`   BIGINT(20)   NOT NULL COMMENT '退药记录ID',
    `medicine_id` BIGINT(20)   NOT NULL COMMENT '药品ID',
    `batch_id`    BIGINT(20)   DEFAULT NULL COMMENT '批次ID',
    `quantity`    INT(11)      NOT NULL COMMENT '退药数量',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `create_by`   VARCHAR(64)  DEFAULT NULL COMMENT '创建人',
    `update_by`   VARCHAR(64)  DEFAULT NULL COMMENT '更新人',
    `del_flag`    TINYINT(1)   DEFAULT 0 COMMENT '逻辑删除',
    `remark`      VARCHAR(512) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`id`),
    KEY `idx_return_item_return` (`return_id`),
    KEY `idx_return_item_medicine` (`medicine_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退药明细表';

-- ==================== 初始化模拟患者 ====================
INSERT IGNORE INTO `med_patient`
(`id`, `patient_no`, `patient_name`, `gender`, `age`, `phone`, `status`)
VALUES
(1, 'P202612070001', '测试患者一', 1, 35, '13800000001', 1),
(2, 'P202612070002', '测试患者二', 2, 42, '13800000002', 1);

-- ==================== 说明 ====================
-- 1. 如果 ALTER TABLE 报字段已存在，说明之前已经执行过，可忽略。
-- 2. workflow_status 是新流程主状态，audit_status/status 保留兼容旧字段。
-- 3. 处方发药后请务必写入 med_stock_flow。
