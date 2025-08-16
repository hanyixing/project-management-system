package com.pm.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.pm.entity.Project;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * 项目Mapper接口
 */
@Mapper
public interface ProjectMapper extends BaseMapper<Project> {
    
    /**
     * 根据管理员ID查找项目
     * @param managerId 管理员ID
     * @return 项目列表
     */
    @Select("SELECT * FROM projects WHERE manager_id = #{managerId}")
    List<Project> findByManagerId(String managerId);
    
    /**
     * 根据状态查找项目
     * @param status 项目状态
     * @return 项目列表
     */
    @Select("SELECT * FROM projects WHERE status = #{status}")
    List<Project> findByStatus(String status);
}