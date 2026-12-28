package vn.hoidanit.jobhunter.service.impl;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonMappingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataAccessException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Service;
import vn.hoidanit.jobhunter.service.RedisService;

import java.time.Duration;

@Service
@Slf4j
public class RedisServiceImpl implements RedisService {
    private final StringRedisTemplate stringRedisTemplate;
    private final ObjectMapper mapper;

    public RedisServiceImpl(StringRedisTemplate stringRedisTemplate, ObjectMapper mapper) {
        this.stringRedisTemplate = stringRedisTemplate;
        this.mapper = mapper;
    }

    @Override
    public <T> void set(String key, T value, Duration TTL) {
        // Implementation for setting a value in Redis with a time-to-live (TTL)
        try {
            String json = mapper.writeValueAsString(value);
            stringRedisTemplate.opsForValue().set(key, json, TTL);
        } catch (JsonProcessingException | DataAccessException e) {
            log.error("Error occurred while setting value in Redis", e);
        }
    }

    @Override
    public <T> T get(String key, Class<T> clazz) {
        // Implementation for retrieving a value from Redis and converting it to the specified class
        try {
            String json = stringRedisTemplate.opsForValue().get(key);
            if (json == null) {
                return null;
            }
            return mapper.readValue(json, clazz);
        } catch (JsonProcessingException | DataAccessException e) {
            log.error("Error reading cache: {}", key, e);
            return null;
        }
    }

    @Override
    public void delete(String key) {
        // Implementation for deleting a key from Redis
        try {
            stringRedisTemplate.delete(key);
        } catch (DataAccessException e) {
            log.error("Error deleting cache: {}", key, e);
        }
    }
    @Override
    public boolean hasKey(String key) {
        // Implementation for checking if a key exists in Redis
        try {
            return stringRedisTemplate.hasKey(key);
        } catch (DataAccessException e) {
            log.error("Error checking cache existence: {}", key, e);
            return false;
        }
    }

}