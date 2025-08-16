package com.pm;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 项目管理系统主启动类
 * 
 * @author PM Team
 * @version 1.0.0
 */
@SpringBootApplication
public class PmApplication {

    public static void main(String[] args) {
        SpringApplication.run(PmApplication.class, args);
        System.out.println("\n" +
                "=================================================\n" +
                "  项目管理系统后端服务启动成功！\n" +
                "  访问地址: http://localhost:8080\n" +
                "  API文档: http://localhost:8080/swagger-ui.html\n" +
                "=================================================\n");
    }

}