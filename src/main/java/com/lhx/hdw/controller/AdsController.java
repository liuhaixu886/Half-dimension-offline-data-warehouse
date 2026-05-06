package com.lhx.hdw.controller;

import com.lhx.hdw.entity.*;
import com.lhx.hdw.mapper.AdsMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class AdsController {

    @Autowired
    private AdsMapper adsMapper;

    @GetMapping("/trade/stats")
    public Map<String, Object> getTradeStats(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectTradeStats(startDate, endDate));
        return result;
    }

    @GetMapping("/trade/province")
    public Map<String, Object> getTradeByProvince(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectTradeStatsByProvince(startDate, endDate));
        return result;
    }

    @GetMapping("/product/trademark")
    public Map<String, Object> getTradeByTm(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectTradeStatsByTm(startDate, endDate));
        return result;
    }

    @GetMapping("/product/category")
    public Map<String, Object> getTradeByCate(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectTradeStatsByCate(startDate, endDate));
        return result;
    }

    @GetMapping("/product/sku-top")
    public Map<String, Object> getSkuTop(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectSkuCartFavorTop(startDate, endDate));
        return result;
    }

    @GetMapping("/user/stats")
    public Map<String, Object> getUserStats(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectUserStats(startDate, endDate));
        return result;
    }

    @GetMapping("/user/convert")
    public Map<String, Object> getUserConvert(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectUserActionConvert(startDate, endDate));
        return result;
    }

    @GetMapping("/traffic/channel")
    public Map<String, Object> getTrafficByChannel(@RequestParam String startDate, @RequestParam String endDate) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectTrafficStatsByChannel(startDate, endDate));
        return result;
    }

    @GetMapping("/profile/distribution")
    public Map<String, Object> getProfileDistribution(@RequestParam(defaultValue = "2026-04-26") String dt) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectProfileDistribution(dt));
        return result;
    }

    @GetMapping("/profile/detail")
    public Map<String, Object> getUserProfileDetail(@RequestParam Long userId, @RequestParam(defaultValue = "2026-04-26") String dt) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectUserProfileDetail(userId, dt));
        return result;
    }

    @GetMapping("/profile/list")
    public Map<String, Object> getUserProfileList(@RequestParam(defaultValue = "2026-04-26") String dt) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectUserProfileList(dt));
        return result;
    }

    @GetMapping("/profile/recommend")
    public Map<String, Object> getUserRecommend(@RequestParam Long userId, @RequestParam(defaultValue = "2026-04-26") String dt) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectUserRecommend(userId, dt));
        return result;
    }

    // ========== 用户账号登录 ==========
    @PostMapping("/mall/login")
    public Map<String, Object> login(@RequestBody Map<String, String> body) {
        Map<String, Object> result = new HashMap<>();
        String loginName = body.get("loginName");
        UserAccount user = adsMapper.selectUserByLoginName(loginName);
        if (user == null) {
            result.put("code", 401);
            result.put("msg", "用户不存在");
        } else {
            // 密码为空时直接登录成功
            result.put("code", 200);
            result.put("msg", "登录成功");
            result.put("data", user);
        }
        return result;
    }

    @GetMapping("/mall/userinfo")
    public Map<String, Object> getUserInfo(@RequestParam Long userId) {
        Map<String, Object> result = new HashMap<>();
        UserAccount user = adsMapper.selectUserById(userId);
        if (user != null) {
            result.put("code", 200);
            result.put("data", user);
        } else {
            result.put("code", 404);
            result.put("msg", "用户不存在");
        }
        return result;
    }

    @GetMapping("/mall/order-history")
    public Map<String, Object> getOrderHistory(@RequestParam Long userId) {
        Map<String, Object> result = new HashMap<>();
        result.put("code", 200);
        result.put("data", adsMapper.selectUserOrderHistory(userId));
        return result;
    }
}
