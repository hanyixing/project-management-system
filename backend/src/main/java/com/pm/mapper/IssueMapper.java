package com.pm.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.pm.entity.Issue;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * 问题Mapper接口
 */
@Mapper
public interface IssueMapper extends BaseMapper<Issue> {
    
    /**
     * 根据项目ID查找问题
     * @param projectId 项目ID
     * @return 问题列表
     */
    @Select("SELECT * FROM issues WHERE project_id = #{projectId}")
    List<Issue> findByProjectId(String projectId);
    
    /**
     * 根据报告人ID查找问题
     * @param reporterId 报告人ID
     * @return 问题列表
     */
    @Select("SELECT * FROM issues WHERE reporter_id = #{reporterId}")
    List<Issue> findByReporterId(String reporterId);
    
    /**
     * 根据分配人ID查找问题
     * @param assigneeId 分配人ID
     * @return 问题列表
     */
    @Select("SELECT * FROM issues WHERE assignee_id = #{assigneeId}")
    List<Issue> findByAssigneeId(String assigneeId);
    
    /**
     * 根据状态查找问题
     * @param status 问题状态
     * @return 问题列表
     */
    @Select("SELECT * FROM issues WHERE status = #{status}")
    List<Issue> findByStatus(String status);
    
    /**
     * 根据优先级查找问题
     * @param priority 优先级
     * @return 问题列表
     */
    @Select("SELECT * FROM issues WHERE priority = #{priority}")
    List<Issue> findByPriority(String priority);
}