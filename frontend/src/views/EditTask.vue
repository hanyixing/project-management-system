<template>
  <div class="edit-task">
    <div class="page-header">
      <el-breadcrumb separator="/">
        <el-breadcrumb-item :to="{ path: '/' }">首页</el-breadcrumb-item>
        <el-breadcrumb-item :to="{ path: '/tasks' }">任务管理</el-breadcrumb-item>
        <el-breadcrumb-item :to="{ path: `/tasks/${route.params.id}` }">任务详情</el-breadcrumb-item>
        <el-breadcrumb-item>编辑任务</el-breadcrumb-item>
      </el-breadcrumb>
      <h1>编辑任务</h1>
    </div>

    <div class="content-container">
      <el-card>
        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          label-width="120px"
          v-loading="loading"
        >
          <el-form-item label="任务标题" prop="title">
            <el-input v-model="form.title" placeholder="请输入任务标题" />
          </el-form-item>

          <el-form-item label="任务描述" prop="description">
            <el-input
              v-model="form.description"
              type="textarea"
              :rows="4"
              placeholder="请输入任务描述"
            />
          </el-form-item>

          <el-form-item label="所属项目" prop="projectId">
            <el-select v-model="form.projectId" placeholder="请选择所属项目">
              <el-option
                v-for="project in projects"
                :key="project.id"
                :label="project.name"
                :value="project.id"
              />
            </el-select>
          </el-form-item>

          <el-form-item label="任务状态" prop="status">
            <el-select v-model="form.status" placeholder="请选择任务状态">
              <el-option label="待开始" value="todo" />
              <el-option label="进行中" value="in_progress" />
              <el-option label="已完成" value="completed" />
              <el-option label="已取消" value="cancelled" />
            </el-select>
          </el-form-item>

          <el-form-item label="优先级" prop="priority">
            <el-select v-model="form.priority" placeholder="请选择优先级">
              <el-option label="低" value="low" />
              <el-option label="中" value="medium" />
              <el-option label="高" value="high" />
              <el-option label="紧急" value="urgent" />
            </el-select>
          </el-form-item>

          <el-form-item label="指派给" prop="assigneeId">
            <el-select v-model="form.assigneeId" placeholder="请选择执行人">
              <el-option
                v-for="user in users"
                :key="user.id"
                :label="user.realName"
                :value="user.id"
              />
            </el-select>
          </el-form-item>

          <el-form-item label="截止日期" prop="dueDate">
            <el-date-picker
              v-model="form.dueDate"
              type="date"
              placeholder="选择截止日期"
              format="YYYY-MM-DD"
              value-format="YYYY-MM-DD"
            />
          </el-form-item>

          <el-form-item>
            <el-button type="primary" @click="handleSubmit" :loading="submitting">
              保存修改
            </el-button>
            <el-button @click="handleCancel">取消</el-button>
          </el-form-item>
        </el-form>
      </el-card>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
// import { taskApi } from '@/api/task'
// import { projectApi } from '@/api/project'
// import { userApi } from '@/api/user'

const route = useRoute()
const router = useRouter()
const formRef = ref<FormInstance>()
const loading = ref(false)
const submitting = ref(false)
const projects = ref<any[]>([])
const users = ref<any[]>([])

const form = reactive({
  title: '',
  description: '',
  projectId: '',
  status: 'todo',
  priority: 'medium',
  assigneeId: '',
  dueDate: ''
})

const rules: FormRules = {
  title: [
    { required: true, message: '请输入任务标题', trigger: 'blur' },
    { min: 2, max: 100, message: '任务标题长度在 2 到 100 个字符', trigger: 'blur' }
  ],
  description: [
    { required: true, message: '请输入任务描述', trigger: 'blur' }
  ],
  projectId: [
    { required: true, message: '请选择所属项目', trigger: 'change' }
  ],
  status: [
    { required: true, message: '请选择任务状态', trigger: 'change' }
  ],
  priority: [
    { required: true, message: '请选择优先级', trigger: 'change' }
  ],
  assigneeId: [
    { required: true, message: '请选择执行人', trigger: 'change' }
  ],
  dueDate: [
    { required: true, message: '请选择截止日期', trigger: 'change' }
  ]
}

const loadTask = async () => {
  try {
    loading.value = true
    const taskId = route.params.id as string
    
    // 模拟数据加载
    await new Promise(resolve => setTimeout(resolve, 500))
    
    // 模拟任务数据
    const mockTasks = {
      '1': {
        title: '用户登录功能开发',
        description: '实现用户登录、注册、密码重置等功能',
        projectId: '1',
        status: 'in_progress',
        priority: 'high',
        assigneeId: '1',
        dueDate: '2024-02-15'
      },
      '2': {
        title: '商品管理模块',
        description: '开发商品的增删改查功能',
        projectId: '1',
        status: 'todo',
        priority: 'medium',
        assigneeId: '2',
        dueDate: '2024-02-20'
      },
      '3': {
        title: 'UI界面设计',
        description: '设计移动端应用的用户界面',
        projectId: '2',
        status: 'completed',
        priority: 'high',
        assigneeId: '3',
        dueDate: '2024-02-10'
      }
    }
    
    const taskData = mockTasks[taskId as keyof typeof mockTasks]
    if (taskData) {
      Object.assign(form, taskData)
    } else {
      ElMessage.error('任务不存在')
      router.push('/tasks')
    }
  } catch (error) {
    console.error('加载任务信息失败:', error)
    ElMessage.error('加载任务信息失败')
  } finally {
    loading.value = false
  }
}

const loadProjects = async () => {
  try {
    // 模拟项目数据
    projects.value = [
      { id: '1', name: '电商平台重构项目' },
      { id: '2', name: '移动端APP开发' },
      { id: '3', name: '数据分析平台' }
    ] as any
  } catch (error) {
    console.error('加载项目列表失败:', error)
  }
}

const loadUsers = async () => {
  try {
    // 模拟用户数据
    users.value = [
      { id: '1', realName: '张三' },
      { id: '2', realName: '李四' },
      { id: '3', realName: '王五' },
      { id: '4', realName: '赵六' }
    ] as any
  } catch (error) {
    console.error('加载用户列表失败:', error)
  }
}

const handleSubmit = async () => {
  if (!formRef.value) return
  
  try {
    await formRef.value.validate()
    
    submitting.value = true
    
    // 模拟API调用
    await new Promise(resolve => setTimeout(resolve, 1000))
    
    // 这里应该调用真实的API
    // await taskApi.updateTask(route.params.id as string, form)
    
    ElMessage.success('任务更新成功')
    router.push(`/tasks/${route.params.id}`)
  } catch (error) {
    console.error('更新任务失败:', error)
    ElMessage.error('更新任务失败')
  } finally {
    submitting.value = false
  }
}

const handleCancel = () => {
  ElMessageBox.confirm(
    '确定要取消编辑吗？未保存的修改将会丢失。',
    '确认取消',
    {
      confirmButtonText: '确定',
      cancelButtonText: '继续编辑',
      type: 'warning'
    }
  ).then(() => {
    router.push(`/tasks/${route.params.id}`)
  }).catch(() => {
    // 用户取消
  })
}

onMounted(() => {
  loadTask()
  loadProjects()
  loadUsers()
})
</script>

<style scoped>
.edit-task {
  padding: 20px;
}

.page-header {
  margin-bottom: 20px;
}

.page-header h1 {
  margin: 10px 0;
  font-size: 24px;
  font-weight: 500;
  color: #303133;
}

.content-container {
  max-width: 800px;
}

.el-form {
  padding: 20px;
}

.el-form-item {
  margin-bottom: 22px;
}

.el-input,
.el-select,
.el-date-picker {
  width: 100%;
}

.el-textarea {
  width: 100%;
}
</style>