package xyz.hydar.bmc;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;
import java.util.concurrent.atomic.AtomicLong;

import org.json.JSONObject;

public class DailyRewards {

	//in memory(free rewards if server restarts oh no)
	static final ConcurrentMap<Long, short[]> claimed = new ConcurrentHashMap<>();
	static final AtomicLong LAST_CLAIM_RESET = new AtomicLong();
	static final DateTimeFormatter HHMMSS = DateTimeFormatter.ofPattern("HH:mm:ss");
	static void tryClearNewDay() {
		LAST_CLAIM_RESET.accumulateAndGet(System.currentTimeMillis(), (current, given)->{
			var currentLDT = LocalDate.ofInstant(Instant.ofEpochMilli(current), ZoneId.of("UTC"));
			var givenLDT = LocalDate.ofInstant(Instant.ofEpochMilli(given), ZoneId.of("UTC"));
			if(givenLDT.isAfter(currentLDT)){
				claimed.clear();
				return given;
			}
			return current;
		});
	}
	public static JSONObject check(String userID, int rewardID) {
		tryClearNewDay();
		JSONObject reply = new JSONObject();
		boolean success=true;
		for(short id: claimed.computeIfAbsent(Long.parseLong(userID), x->new short[0]))
			if(id == rewardID){
				success=false;
				var now = LocalDateTime.ofInstant(Instant.now(), ZoneId.of("UTC")).plusDays(1);
				var tomorrow = now.toLocalDate().plusDays(1).atStartOfDay();
				var timeLeft = HHMMSS.format(LocalTime.ofSecondOfDay(Duration.between(now, tomorrow).toSeconds()));
				reply.put("hoursToWait", timeLeft);
			}
		reply.put("available", success);
		//IO.println(userID + ", "+rewardID+", "+reply);
		return reply;
	}
	public static boolean claim(String userID, int rewardID, String token) {
		tryClearNewDay();
		if(rewardID!=3)//TODO: auth btd5 client
			Profile.verifyNK(userID, token);
		boolean[] res = new boolean[1];
		claimed.compute(Long.parseLong(userID), (k, v)->{
			boolean su = true;
			if(v==null)
				v = new short[0];
			for(short id: v)
				if(id == rewardID){
					su = false;
				}
			res[0]=su;
			if(su){
				Profile.addDailyStreak(userID, ""+rewardID);
				var newArr = Arrays.copyOf(v, v.length+1);
				newArr[v.length] = (short)rewardID;
				return newArr;
			}
			return v;
		});
		//IO.println(userID + ", "+rewardID+", "+res[0]);
		return res[0];
	}
}
