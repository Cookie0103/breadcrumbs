--- 创建数据库
CREATE DATABASE `self_study_rooms` DEFAULT CHARACTER SET utf8;

USE `self_study_rooms`;

CREATE TABLE `fater_colleges` (
	`id` int AUTO_INCREMENT COMMENT '记录ID',
	`name` varchar(20) NOT NULL COMMENT '学院名称',
	`create_time` char(19) NOT NULL COMMENT '创建时间',
	 PRIMARY KEY(`id`) 
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '学院信息';

CREATE TABLE `fater_grades` (
	`id` int AUTO_INCREMENT COMMENT '记录ID',
	`name` varchar(20) NOT NULL COMMENT '班级名称',
	`create_time` char(19) NOT NULL COMMENT '创建时间',
	 PRIMARY KEY(`id`) 
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '班级信息';

CREATE TABLE `fater_users` (
	`id` char(13) NOT NULL COMMENT '记录ID',
	`user_name` varchar(32) NOT NULL COMMENT '用户账号',
	`pass_word` varchar(32) NOT NULL COMMENT '用户密码',
	`name` varchar(20) COMMENT '用户姓名',
	`gender` char(2) COMMENT '用户性别',
	`age` int COMMENT '用户年龄',
	`type` int NOT NULL COMMENT '用户身份 0-系统管理 1-普通管理 2-在校学生',
	`status` int NOT NULL COMMENT '用户状态 0-正常 1-异常',
	 PRIMARY KEY(`id`) 
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '系统用户';

CREATE TABLE `fater_students` (
	`id` char(13) NOT NULL COMMENT '学生学号',
	`total` float DEFAULT 0.0 COMMENT '学习时长',
	`grade_id` int NOT NULL COMMENT '所属班级',
	`college_id` int NOT NULL COMMENT '所属班级',
	 PRIMARY KEY(`id`), 
	FOREIGN KEY(id) REFERENCES fater_users(id), 
	FOREIGN KEY(college_id) REFERENCES fater_colleges(id), 
	FOREIGN KEY(grade_id) REFERENCES fater_grades(id)
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '学生信息';

CREATE TABLE `fater_black_logs` (
	`id` int AUTO_INCREMENT NOT NULL COMMENT '记录ID',
	`student_id` char(13) NOT NULL COMMENT '学生学号',
	`into_time` char(10) NOT NULL COMMENT '加入时间',
	`out_time` char(10) COMMENT '离开时间',
	`reason` varchar(125) NOT NULL COMMENT '加入理由',
	 PRIMARY KEY(`id`), 
	FOREIGN KEY(student_id) REFERENCES fater_users(id)
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '黑名单';

CREATE TABLE `fater_rooms` (
	`id` int AUTO_INCREMENT COMMENT '记录ID',
	`name` varchar(20) NOT NULL COMMENT '区域名称',
	`intro` varchar(125) NOT NULL COMMENT '区域描述',
	`rnums` int NOT NULL COMMENT '行数',
	`cnums` int NOT NULL COMMENT '列数',
	`total` int NOT NULL COMMENT '总人数',
	`max_total` int NOT NULL COMMENT '最大可预约总人数',
	 PRIMARY KEY(`id`) 
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '自习区域';

CREATE TABLE `fater_make_logs` (
	`id` int AUTO_INCREMENT COMMENT '记录ID',
	`student_id` char(13) NOT NULL COMMENT '学生学号',
	`room_id` int NOT NULL COMMENT '自习室ID',
	`place` varchar(20) NOT NULL COMMENT '预定位置',
	`create_time` char(19) NOT NULL COMMENT '提交时间',
	`make_time` char(10) NOT NULL COMMENT '预约时间',
	`start_time` char(19) COMMENT '登记时间',
	`end_time` char(19) COMMENT '结束时间',
	`status` int NOT NULL COMMENT '预约状态 0-预约 1-使用 2-离开 3-爽约',
	 PRIMARY KEY(`id`) , 
	FOREIGN KEY(student_id) REFERENCES fater_users(id), 
	FOREIGN KEY(room_id) REFERENCES fater_rooms(id)
)ENGINE=INNODB DEFAULT CHARSET=UTF8 COMMENT '预约记录';

-- 添加测试数据
INSERT INTO fater_colleges (name, create_time) VALUES ('软件工程', '2010-09-10 00:00:00');
INSERT INTO fater_colleges (name, create_time) VALUES ('土木工程', '2010-09-10 00:00:00');

INSERT INTO fater_grades (name, create_time) VALUES ('一年级一班', '2010-09-10 00:00:00');
INSERT INTO fater_grades (name, create_time) VALUES ('一年级二班', '2010-09-10 00:00:00');
INSERT INTO fater_grades (name, create_time) VALUES ('二年级一班', '2010-09-10 00:00:00');
INSERT INTO fater_grades (name, create_time) VALUES ('二年级二班', '2010-09-10 00:00:00');
INSERT INTO fater_grades (name, create_time) VALUES ('三年级一班', '2010-09-10 00:00:00');
INSERT INTO fater_grades (name, create_time) VALUES ('三年级二班', '2010-09-10 00:00:00');

INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('1', 'admin', 'admin', '张三丰', '男', 50, 0, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('M200910010001', 'zhangcuishan', 'zhangcuishan', '张翠山', '男', 45, 1, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('M200910010002', 'songyuanqiao', 'songyuanqiao', '宋远桥', '男', 48, 1, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('M200910010003', 'jixiaofu', 'jixiaofu', '纪晓芙', '女', 35, 1, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('M200910010004', 'yinliting', 'yinliting', '殷梨亭', '男', 36, 1, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('S202009100001', 'zhangwuji', 'zhangwuji', '张无忌', '男', 20, 2, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('S202009100002', 'songqingshu', 'songqingshu', '宋青书', '男', 20, 2, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('S202009100003', 'zhaomin', 'zhaomin', '赵敏', '女', 20, 2, 0);
INSERT INTO fater_users (id, user_name, pass_word, name, gender, age, type, status) VALUES ('S202009100004', 'yangbuhui', 'yangbuhui', '杨不悔', '女', 19, 2, 0);

INSERT INTO fater_students (id, total, grade_id, college_id) VALUES ('S202009100001', 0, 1, 1);
INSERT INTO fater_students (id, total, grade_id, college_id) VALUES ('S202009100002', 0, 2, 1);
INSERT INTO fater_students (id, total, grade_id, college_id) VALUES ('S202009100003', 0, 2, 1);
INSERT INTO fater_students (id, total, grade_id, college_id) VALUES ('S202009100004', 0, 1, 1);

INSERT INTO fater_rooms (id, name, intro, rnums, cnums, total, max_total) VALUES (1, '一号楼A区', '安静舒适，环境良好', 5, 5, 25, 15);
INSERT INTO fater_rooms (id, name, intro, rnums, cnums, total, max_total) VALUES (2, '一号楼B区', '宽敞明亮，阳光明媚', 6, 6, 36, 20);
INSERT INTO fater_rooms (id, name, intro, rnums, cnums, total, max_total) VALUES (3, '一号楼C区', '座位多，适合学习', 8, 8, 64, 50);