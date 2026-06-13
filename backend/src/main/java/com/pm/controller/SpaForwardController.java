package com.pm.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

/**
 * SPA前端路由转发控制器
 *
 * Vue Router 使用 HTML5 History 模式，当用户直接访问或刷新非根路径时，
 * 需要将请求转发到 index.html，由 Vue Router 在客户端接管路由。
 *
 * 路径匹配规则：
 * - 不包含文件扩展名的路径（如 /projects、/issues/my）视为前端路由，转发到 index.html
 * - 包含文件扩展名的路径（如 /assets/index.js、/favicon.ico）视为静态资源，不匹配此控制器
 */
@Controller
public class SpaForwardController {

    /**
     * 匹配所有不包含文件扩展名的请求路径，转发到 index.html
     * 正则 [^\\.]* 表示路径段中不包含点号，从而排除静态资源文件
     */
    @RequestMapping(value = {
            "/{path:[^\\.]*}",
            "/{path:[^\\.]*}/{subpath:[^\\.]*}",
            "/{path:[^\\.]*}/{subpath:[^\\.]*}/{remaining:[^\\.]*}"
    })
    public String forwardToIndex() {
        return "forward:/index.html";
    }
}
