use course_management;

create table t_user(
	user_id int primary key auto_increment,
	username varchar(255),
	password varchar(255),
	name varchar(255),
	mail varchar(255),
	birthday date,
	identity int
);

create table t_course(
	course_id int primary key auto_increment,
	name varchar(255),
	creator_id int,
	syllabus text comment '课程大纲',
	assMethod varchar(255) comment '考核方式',
	score float comment '学分',
	time int comment '学时'
);

alter table t_course add constraint fk_creator_id_for_course
foreign key(creator_id) references t_user(user_id) on delete cascade;

alter table t_course drop foreign key fk_creator_id;

create table t_class(
	class_id int primary key auto_increment,
	name varchar(255),
	course_id int,
	class_code varchar(255),
	constraint fk_course_id
	foreign key(course_id) references t_course(course_id)
);

alter table t_class drop foreign key fk_course_id;

alter table t_class add constraint fk_course_id_for_class
foreign key(course_id) references t_course(course_id) on delete cascade;

create table t_process(
	process_id int primary key auto_increment,
	name varchar(255),
	course_id int,
	class_id int,
	time date,
	constraint fk_class_id_for_process
	foreign key(class_id) references t_class(class_id),
	constraint fk_course_id_for_process
	foreign key(course_id) references t_course(course_id)
);

alter table t_process drop foreign key fk_class_id_for_process;
alter table t_process add constraint fk_class_id_for_process
	foreign key(class_id) references t_class(class_id) on delete cascade;

alter table t_process drop foreign key fk_course_id_for_process;

alter table t_process add constraint fk_course_id_for_process
	foreign key(course_id) references t_course(course_id) on delete cascade;


create table t_resource(
	res_id int primary key auto_increment,
	res_code int comment "同一项资源，支持历史更新，更新前后该值不变，通过 `date` 查看最新的",
	name varchar(255),
	process_id int comment "process_id：为 -1 时，为公共资源, 对于上传时为公共资源的资源, 存储两份, 一份在进度, 一份在公共区",
	course_id int,
	type varchar(255) comment "取文件的后缀，若没有后缀，默认为 txt",
	data blob,
	date datetime,
	tag varchar(255),
	constraint fk_process_id_for_res
	foreign key(process_id) references t_process(process_id),
	constraint fk_course_id_for_res
	foreign key(course_id) references t_course(course_id)
);

alter table t_resource drop foreign key fk_process_id_for_res;
alter table t_resource add constraint fk_process_id_for_res
	foreign key(process_id) references t_process(process_id);

create table t_exer(
	exer_id int primary key auto_increment,
	class_id int comment "`class_id & course_id`：为 `-1` 时，表示该项存在题库中，作为模板",
	course_id int,
	creator_id int,
	begin_time datetime,
	end_time datetime,
	is_public boolean comment "是否在题库中公开，可被克隆",
	name varchar(255),
	is_multi boolean comment "是否允许多次提交",
	score int,
	constraint fk_class_id_for_exer
	foreign key(class_id) references t_class(class_id),
	constraint fk_course_id_for_exer
	foreign key(course_id) references t_course(course_id),
	constraint fk_creator_id_for_exer
	foreign key(creator_id) references t_user(user_id)
);



create table t_prob(
	prob_id int primary key auto_increment,
	is_public boolean,
	type int comment "`type` 为 题目类型：选择题；判断题；解答题；编程题",
	creator_id int,
	create_time datetime,
	description varchar(255) comment "题面",
	content varchar(255) comment "选项",
	answer varchar(255) comment "答案",
	analysis varchar(255) comment "详细解析",
	constraint fk_creator_id_for_prob
	foreign key(creator_id) references t_user(user_id)
);

# 用户-课程-班级表
create table t_user_course_class(
	user_id int,
	course_id int,
	class_id int,
	identity int,
	primary key(user_id,course_id,class_id),
	constraint fk_user_id_for_ucc
	foreign key(user_id) references t_user(user_id),
	constraint fk_course_id_for_ucc
	foreign key(course_id) references t_course(course_id),
	constraint fk_class_id_for_ucc
	foreign key(class_id) references t_class(class_id)
);

create table t_stu_prob_exer(
	stu_id int comment "`stu_id`：学生 `id` 为 `-1` 时代表标准得分分配",
	prob_id int comment "`prob_id`：题目 `id` 为 `-1` 时学生任务总分",
	exer_id int,
	score int,
	comment varchar(255),
	submit varchar(255) comment "学生作答",
	is_finish boolean comment "学生是否完成该任务",
	is_check boolean comment "学生的该任务是否已被批改",
	idx int comment "题目在任务中的题号",
	constraint fk_stu_id_for_spe
	foreign key(stu_id) references t_user(user_id),
	constraint fk_prob_id_for_spe
	foreign key(prob_id) references t_prob(prob_id)
);

alter table t_stu_prob_exer add constraint pk_spe primary key(stu_id,prob_id,exer_id);

create table t_wrong(
	stu_id int,
	prob_id int,
	exer_id int,
	primary key(stu_id,prob_id,exer_id),
	constraint fk_stu_id_for_wrong
	foreign key(stu_id) references t_user(user_id),
	constraint fk_prob_id_for_wrong
	foreign key(prob_id) references t_prob(prob_id),
	constraint fk_exer_id_for_wrong
	foreign key(exer_id) references t_exer(exer_id)
);

create table t_collect(
	stu_id int,
	prob_id int,
	primary key(stu_id,prob_id),
	constraint fk_stu_id_for_collect
	foreign key(stu_id) references t_user(user_id),
	constraint fk_prob_id_for_collect
	foreign key(prob_id) references t_prob(prob_id)
);

create table t_tag(
	tag_id int primary key auto_increment,
	name varchar(255)
);


# 创建 unique 约束
alter table t_user 
add constraint unique_username_for_user unique(username);

alter table t_course
add constraint unique_name_for_course unique(name);

alter table t_class
add constraint unique_classCode_for_class unique(class_code);

alter table t_resource
modify column res_code varchar(255);

ALTER TABLE t_prob
ADD COLUMN tag_ls varchar(255);

alter table t_exer 
drop column problems;

insert into t_class (class_id) values(-1);
insert into t_course (course_id) values(-1);

delete from t_exer
where class_id != -1;

insert into t_user(user_id) values(-1);

delete from t_user_course_class
where course_id = -1 and class_id=-1;