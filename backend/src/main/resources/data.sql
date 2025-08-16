-- 项目管理系统数据库初始化脚本
-- SQLite数据库

-- 清理现有数据（如果存在）
DROP TABLE IF EXISTS daily_report_attachments;
DROP TABLE IF EXISTS daily_reports;
DROP TABLE IF EXISTS issue_attachments;
DROP TABLE IF EXISTS issue_comments;
DROP TABLE IF EXISTS issues;
DROP TABLE IF EXISTS task_attachments;
DROP TABLE IF EXISTS task_comments;
DROP TABLE IF EXISTS task_time_logs;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS project_members;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS user_roles;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS users;

-- 创建用户表
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    real_name VARCHAR(100),
    avatar VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 创建角色表
CREATE TABLE roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL,
    description VARCHAR(255),
    permissions TEXT,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 创建用户角色关联表
CREATE TABLE user_roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id VARCHAR(36) NOT NULL,
    role_id INTEGER NOT NULL,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    UNIQUE(user_id, role_id)
);

-- 创建项目表
CREATE TABLE projects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    status VARCHAR(20) DEFAULT 'PLANNING',
    priority VARCHAR(20) DEFAULT 'MEDIUM',
    manager_id VARCHAR(36),
    start_date DATE,
    end_date DATE,
    budget DECIMAL(15,2),
    progress INTEGER DEFAULT 0,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (manager_id) REFERENCES users(id)
);

-- 创建项目成员表
CREATE TABLE project_members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_id INTEGER NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    role VARCHAR(50),
    joined_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(project_id, user_id)
);

-- 创建任务表
CREATE TABLE tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    status VARCHAR(20) DEFAULT 'TODO',
    priority VARCHAR(20) DEFAULT 'MEDIUM',
    type VARCHAR(50),
    project_id INTEGER,
    assignee_id VARCHAR(36),
    reporter_id VARCHAR(36),
    parent_task_id INTEGER,
    estimated_hours DECIMAL(8,2),
    actual_hours DECIMAL(8,2),
    progress INTEGER DEFAULT 0,
    start_date DATE,
    due_date DATE,
    completed_time DATETIME,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id),
    FOREIGN KEY (assignee_id) REFERENCES users(id),
    FOREIGN KEY (reporter_id) REFERENCES users(id),
    FOREIGN KEY (parent_task_id) REFERENCES tasks(id)
);

-- 创建任务时间记录表
CREATE TABLE task_time_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id INTEGER NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    hours DECIMAL(8,2) NOT NULL,
    description TEXT,
    work_date DATE NOT NULL,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 创建任务评论表
CREATE TABLE task_comments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id INTEGER NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    content TEXT NOT NULL,
    parent_comment_id INTEGER,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (parent_comment_id) REFERENCES task_comments(id)
);

-- 创建任务附件表
CREATE TABLE task_attachments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id INTEGER NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size BIGINT,
    file_type VARCHAR(100),
    uploaded_by VARCHAR(36) NOT NULL,
    uploaded_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(id)
);

-- 创建问题表
CREATE TABLE issues (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    type VARCHAR(50) DEFAULT 'BUG',
    status VARCHAR(20) DEFAULT 'OPEN',
    priority VARCHAR(20) DEFAULT 'MEDIUM',
    severity VARCHAR(20) DEFAULT 'MEDIUM',
    project_id INTEGER,
    reporter_id VARCHAR(36) NOT NULL,
    assignee_id VARCHAR(36),
    reproduce_steps TEXT,
    environment TEXT,
    resolution TEXT,
    resolved_time DATETIME,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id),
    FOREIGN KEY (reporter_id) REFERENCES users(id),
    FOREIGN KEY (assignee_id) REFERENCES users(id)
);

-- 创建问题评论表
CREATE TABLE issue_comments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    issue_id INTEGER NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    content TEXT NOT NULL,
    parent_comment_id INTEGER,
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (issue_id) REFERENCES issues(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (parent_comment_id) REFERENCES issue_comments(id)
);

-- 创建问题附件表
CREATE TABLE issue_attachments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    issue_id INTEGER NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size BIGINT,
    file_type VARCHAR(100),
    uploaded_by INTEGER NOT NULL,
    uploaded_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (issue_id) REFERENCES issues(id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(id)
);

-- 创建日报表
CREATE TABLE daily_reports (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id VARCHAR(36) NOT NULL,
    project_id INTEGER,
    report_date DATE NOT NULL,
    work_content TEXT,
    achievements TEXT,
    problems TEXT,
    tomorrow_plan TEXT,
    suggestions TEXT,
    work_hours DECIMAL(8,2),
    progress INTEGER DEFAULT 0,
    mood VARCHAR(20),
    created_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (project_id) REFERENCES projects(id),
    UNIQUE(user_id, report_date)
);

-- 创建日报附件表
CREATE TABLE daily_report_attachments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    report_id INTEGER NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size BIGINT,
    file_type VARCHAR(100),
    uploaded_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (report_id) REFERENCES daily_reports(id) ON DELETE CASCADE
);

-- 创建索引
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_projects_status ON projects(status);
CREATE INDEX idx_tasks_project ON tasks(project_id);
CREATE INDEX idx_tasks_assignee ON tasks(assignee_id);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_due_date ON tasks(due_date);
CREATE INDEX idx_issues_project ON issues(project_id);
CREATE INDEX idx_issues_reporter ON issues(reporter_id);
CREATE INDEX idx_issues_assignee ON issues(assignee_id);
CREATE INDEX idx_issues_status ON issues(status);
CREATE INDEX idx_daily_reports_user_date ON daily_reports(user_id, report_date);
CREATE INDEX idx_daily_reports_project ON daily_reports(project_id);

-- 插入初始角色数据
INSERT INTO roles (name, description, permissions) VALUES
('ADMIN', '系统管理员', 'ALL'),
('PROJECT_MANAGER', '项目经理', 'PROJECT_MANAGE,TASK_MANAGE,ISSUE_MANAGE,REPORT_VIEW'),
('DEVELOPER', '开发人员', 'TASK_MANAGE,ISSUE_REPORT,REPORT_SUBMIT'),
('TESTER', '测试人员', 'ISSUE_REPORT,TASK_VIEW,REPORT_SUBMIT'),
('VIEWER', '查看者', 'PROJECT_VIEW,TASK_VIEW,ISSUE_VIEW,REPORT_VIEW');

-- 插入初始用户数据（密码为123456的BCrypt加密）
INSERT INTO users (id, username, password_hash, email, real_name) VALUES 
('1', 'admin', '$2a$10$I20Vpl8if/UARXBz7eP0fO8HnWYPTOTu5V1czauIHfHpnlwhSR6PS', 'admin@example.com', '系统管理员'),
('2', 'zhangsan', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'zhangsan@example.com', '张三'),
('3', 'lisi', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'lisi@example.com', '李四'),
('4', 'wangwu', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'wangwu@example.com', '王五'),
('5', 'zhaoliu', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'zhaoliu@example.com', '赵六'),
('6', 'qianqi', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'qianqi@example.com', '钱七');

-- 插入用户角色关联数据
INSERT INTO user_roles (user_id, role_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 3),
(5, 3),
(6, 4);

-- 插入初始项目数据
INSERT INTO projects (name, description, status, priority, manager_id, start_date, end_date, budget, progress) VALUES
('电商平台重构', '对现有电商平台进行技术重构，提升性能和用户体验', 'IN_PROGRESS', 'HIGH', 2, '2024-01-01', '2024-03-31', 500000.00, 65),
('移动端APP开发', '开发公司官方移动端应用，支持iOS和Android平台', 'IN_PROGRESS', 'HIGH', 2, '2024-01-15', '2024-04-15', 300000.00, 45),
('数据分析系统', '构建企业级数据分析和报表系统', 'PLANNING', 'MEDIUM', 2, '2024-02-01', '2024-05-31', 200000.00, 20),
('用户管理系统', '开发统一的用户权限管理系统', 'COMPLETED', 'MEDIUM', 2, '2023-10-01', '2023-12-31', 150000.00, 100);

-- 插入项目成员数据
INSERT INTO project_members (project_id, user_id, role) VALUES
(1, 2, 'PROJECT_MANAGER'),
(1, 3, 'FRONTEND_DEVELOPER'),
(1, 4, 'BACKEND_DEVELOPER'),
(1, 5, 'UI_DESIGNER'),
(1, 6, 'TESTER'),
(2, 2, 'PROJECT_MANAGER'),
(2, 3, 'FRONTEND_DEVELOPER'),
(2, 4, 'BACKEND_DEVELOPER'),
(2, 6, 'TESTER'),
(3, 2, 'PROJECT_MANAGER'),
(3, 4, 'BACKEND_DEVELOPER'),
(3, 6, 'TESTER'),
(4, 2, 'PROJECT_MANAGER'),
(4, 3, 'FRONTEND_DEVELOPER'),
(4, 4, 'BACKEND_DEVELOPER');

-- 插入初始任务数据
INSERT INTO tasks (title, description, status, priority, type, project_id, assignee_id, reporter_id, estimated_hours, actual_hours, progress, start_date, due_date) VALUES
('用户登录模块重构', '重构用户登录模块，支持多种登录方式', 'COMPLETED', 'HIGH', 'FEATURE', 1, 3, 2, 16.0, 18.0, 100, '2024-01-01', '2024-01-10'),
('商品搜索优化', '优化商品搜索功能，提升搜索速度和准确性', 'IN_PROGRESS', 'HIGH', 'ENHANCEMENT', 1, 4, 2, 24.0, 16.0, 70, '2024-01-05', '2024-01-20'),
('支付模块开发', '开发新的支付模块，支持多种支付方式', 'TODO', 'HIGH', 'FEATURE', 1, 4, 2, 32.0, 0.0, 0, '2024-01-15', '2024-02-15'),
('UI界面设计', '设计电商平台新版UI界面', 'IN_PROGRESS', 'MEDIUM', 'DESIGN', 1, 5, 2, 40.0, 25.0, 60, '2024-01-01', '2024-01-25'),
('移动端首页开发', '开发移动端应用首页', 'IN_PROGRESS', 'HIGH', 'FEATURE', 2, 3, 2, 20.0, 12.0, 60, '2024-01-15', '2024-02-01'),
('用户注册功能', '开发移动端用户注册功能', 'TODO', 'MEDIUM', 'FEATURE', 2, 3, 2, 16.0, 0.0, 0, '2024-01-20', '2024-02-05'),
('数据库设计', '设计数据分析系统数据库结构', 'COMPLETED', 'HIGH', 'DESIGN', 3, 4, 2, 12.0, 14.0, 100, '2024-02-01', '2024-02-05'),
('API接口开发', '开发数据分析系统API接口', 'TODO', 'HIGH', 'FEATURE', 3, 4, 2, 40.0, 0.0, 0, '2024-02-05', '2024-02-25');

-- 插入任务时间记录数据
INSERT INTO task_time_logs (task_id, user_id, hours, description, work_date) VALUES
(1, 3, 8.0, '完成登录页面开发', '2024-01-02'),
(1, 3, 6.0, '完成登录逻辑开发', '2024-01-03'),
(1, 3, 4.0, '修复登录bug和测试', '2024-01-04'),
(2, 4, 8.0, '分析搜索性能问题', '2024-01-06'),
(2, 4, 8.0, '优化搜索算法', '2024-01-07'),
(4, 5, 8.0, '设计首页UI', '2024-01-02'),
(4, 5, 8.0, '设计商品列表页UI', '2024-01-03'),
(4, 5, 9.0, '设计用户中心UI', '2024-01-04'),
(5, 3, 6.0, '搭建移动端项目框架', '2024-01-16'),
(5, 3, 6.0, '开发首页组件', '2024-01-17'),
(7, 4, 8.0, '设计用户表结构', '2024-02-01'),
(7, 4, 6.0, '设计权限表结构', '2024-02-02');

-- 插入任务评论数据
INSERT INTO task_comments (task_id, user_id, content) VALUES
(1, 2, '请确保登录模块的安全性，添加必要的验证'),
(1, 3, '已添加输入验证和防暴力破解机制'),
(2, 2, '搜索优化进展如何？'),
(2, 4, '已完成算法优化，正在进行性能测试'),
(4, 2, 'UI设计很棒，请注意移动端适配'),
(4, 5, '好的，会确保在各种屏幕尺寸下都有良好体验');

-- 插入问题数据
INSERT INTO issues (title, description, type, status, priority, severity, project_id, reporter_id, assignee_id, reproduce_steps, environment) VALUES
('登录页面在IE浏览器显示异常', '在IE11浏览器中，登录页面布局错乱，按钮无法点击', 'BUG', 'OPEN', 'MEDIUM', 'MEDIUM', 1, 6, 3, '1. 使用IE11打开登录页面\n2. 观察页面布局\n3. 尝试点击登录按钮', 'IE11, Windows 10'),
('商品搜索结果不准确', '搜索某些关键词时，返回的商品结果与关键词不匹配', 'BUG', 'IN_PROGRESS', 'HIGH', 'HIGH', 1, 6, 4, '1. 在搜索框输入"手机"\n2. 点击搜索\n3. 查看搜索结果', 'Chrome, Windows 10'),
('移动端页面加载缓慢', '移动端应用首页加载时间超过5秒，用户体验差', 'PERFORMANCE', 'OPEN', 'HIGH', 'MEDIUM', 2, 6, 3, '1. 打开移动端应用\n2. 观察首页加载时间', 'Android 10, 4G网络'),
('数据导出功能缺失', '用户反馈需要数据导出功能，当前系统不支持', 'FEATURE_REQUEST', 'OPEN', 'MEDIUM', 'LOW', 3, 2, 4, '无', '无');

-- 插入问题评论数据
INSERT INTO issue_comments (issue_id, user_id, content) VALUES
(1, 3, '正在调查IE兼容性问题，预计明天修复'),
(1, 2, '请优先处理，影响部分用户使用'),
(2, 4, '已定位问题，是搜索索引的问题，正在修复'),
(2, 6, '测试确认问题存在，期待修复'),
(3, 3, '正在优化首页加载性能，会减少不必要的请求'),
(4, 4, '数据导出功能已加入开发计划，预计下个版本实现');

-- 插入日报数据
INSERT INTO daily_reports (user_id, project_id, report_date, work_content, achievements, problems, tomorrow_plan, suggestions, work_hours, progress, mood) VALUES
(3, 1, '2024-01-02', '完成用户登录模块前端开发', '1. 完成登录页面UI\n2. 实现登录表单验证\n3. 对接登录API', '无', '继续完成登录模块后续功能', '建议增加登录失败次数限制', 8.0, 80, 'GOOD'),
(4, 1, '2024-01-02', '分析商品搜索性能问题', '1. 定位搜索慢的原因\n2. 制定优化方案', '数据库查询复杂，需要优化', '开始实施搜索优化方案', '建议增加搜索缓存机制', 8.0, 60, 'NORMAL'),
(5, 1, '2024-01-02', '设计电商平台UI界面', '1. 完成首页设计稿\n2. 完成商品列表页设计', '无', '继续设计用户中心页面', '建议统一设计规范', 8.0, 70, 'EXCELLENT'),
(3, 2, '2024-01-16', '搭建移动端项目框架', '1. 初始化React Native项目\n2. 配置基础路由\n3. 集成状态管理', 'React Native版本兼容性问题', '开始开发首页组件', '建议升级到最新稳定版本', 6.0, 50, 'NORMAL'),
(4, 3, '2024-02-01', '设计数据分析系统数据库', '1. 完成用户表设计\n2. 完成权限表设计\n3. 建立表关系', '无', '继续设计业务数据表', '建议添加数据字典', 8.0, 90, 'GOOD');

-- 数据初始化完成
SELECT 'Database initialization completed successfully!' as message;