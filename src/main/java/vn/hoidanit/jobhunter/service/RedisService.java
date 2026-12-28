package vn.hoidanit.jobhunter.service;

import java.time.Duration;

public interface RedisService {
     <T> void set(String key, T value, Duration TTL);

     <T> T get(String key, Class<T> clazz);

    void delete(String key);

    boolean hasKey(String key);
}
