-- ============================================================
-- 创维彩电"智领未来"全场景AI应用大赛 - 报名数据库
-- Database: skyworth_ai_competition
-- Charset: UTF-8
-- ============================================================

CREATE DATABASE IF NOT EXISTS skyworth_ai_competition
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE skyworth_ai_competition;

-- -----------------------------------------------------------
-- 1. 报名主表 - registrations
-- 存储每条报名记录的核心信息（一个课题一张表）
-- -----------------------------------------------------------
DROP TABLE IF EXISTS `registrations`;
CREATE TABLE `registrations` (
    `id`              BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT  COMMENT '报名记录ID',
    `project_name`    VARCHAR(200)     NOT NULL                 COMMENT '课题名称',
    `category`        ENUM('产品研发','营销服务','运营管理','技术创新','用户体验')
                                      NOT NULL                 COMMENT '评比类型',
    `leader_name`     VARCHAR(50)      NOT NULL                 COMMENT '队长姓名',
    `leader_dept`     VARCHAR(100)     NOT NULL                 COMMENT '队长部门',
    `pain_point`      TEXT             NOT NULL                 COMMENT '痛点描述（限500字以内）',
    `status`          TINYINT UNSIGNED NOT NULL DEFAULT 0       COMMENT '状态：0-已提交 1-审核中 2-已通过 3-已退回',
    `submit_time`     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP
                                                               COMMENT '提交时间',
    `review_time`     DATETIME         NULL                     COMMENT '审核时间',
    `reviewer`        VARCHAR(50)      NULL                     COMMENT '审核人',
    `review_remark`   VARCHAR(500)     NULL                     COMMENT '审核备注',
    `created_at`      DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP
                                                               COMMENT '创建时间',
    `updated_at`      DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
                                                               COMMENT '更新时间',
    PRIMARY KEY (`id`),
    INDEX `idx_category`    (`category`),
    INDEX `idx_status`      (`status`),
    INDEX `idx_submit_time` (`submit_time`),
    INDEX `idx_leader_dept` (`leader_dept`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='大赛报名主表';

-- -----------------------------------------------------------
-- 2. 组员表 - team_members
-- 存储每个报名记录下的组员信息（一对多关系）
-- -----------------------------------------------------------
DROP TABLE IF EXISTS `team_members`;
CREATE TABLE `team_members` (
    `id`               BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT  COMMENT '组员记录ID',
    `registration_id`  BIGINT UNSIGNED  NOT NULL                 COMMENT '关联报名记录ID',
    `member_name`      VARCHAR(50)      NOT NULL                 COMMENT '组员姓名',
    `member_dept`      VARCHAR(100)     NOT NULL                 COMMENT '组员部门',
    `sort_order`       TINYINT UNSIGNED NOT NULL DEFAULT 0       COMMENT '排序序号',
    `created_at`       DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP
                                                               COMMENT '创建时间',
    PRIMARY KEY (`id`),
    INDEX `idx_registration_id` (`registration_id`),
    CONSTRAINT `fk_member_registration`
        FOREIGN KEY (`registration_id`)
        REFERENCES `registrations`(`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='报名组员表';

-- -----------------------------------------------------------
-- 3. 评比类型字典表 - categories（可选，用于扩展管理）
-- -----------------------------------------------------------
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
    `id`         TINYINT UNSIGNED NOT NULL AUTO_INCREMENT  COMMENT '类型ID',
    `name`       VARCHAR(20)      NOT NULL                 COMMENT '类型名称',
    `sort_order` TINYINT UNSIGNED NOT NULL DEFAULT 0       COMMENT '排序序号',
    `is_active`  TINYINT(1)       NOT NULL DEFAULT 1       COMMENT '是否启用：1-是 0-否',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='评比类型字典表';

INSERT INTO `categories` (`name`, `sort_order`) VALUES
    ('产品研发', 1),
    ('营销服务', 2),
    ('运营管理', 3),
    ('技术创新', 4),
    ('用户体验', 5);

-- -----------------------------------------------------------
-- 4. 报名状态日志表 - status_logs（可选，用于追踪状态变更）
-- -----------------------------------------------------------
DROP TABLE IF EXISTS `status_logs`;
CREATE TABLE `status_logs` (
    `id`              BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT  COMMENT '日志ID',
    `registration_id` BIGINT UNSIGNED  NOT NULL                 COMMENT '关联报名记录ID',
    `old_status`      TINYINT UNSIGNED NULL                     COMMENT '变更前状态',
    `new_status`      TINYINT UNSIGNED NOT NULL                 COMMENT '变更后状态',
    `operator`        VARCHAR(50)      NOT NULL                 COMMENT '操作人',
    `remark`          VARCHAR(500)     NULL                     COMMENT '操作备注',
    `created_at`      DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP
                                                               COMMENT '操作时间',
    PRIMARY KEY (`id`),
    INDEX `idx_registration_id` (`registration_id`),
    CONSTRAINT `fk_log_registration`
        FOREIGN KEY (`registration_id`)
        REFERENCES `registrations`(`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='报名状态变更日志表';
