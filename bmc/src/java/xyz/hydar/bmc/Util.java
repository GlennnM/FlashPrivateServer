package xyz.hydar.bmc;

import static java.nio.charset.StandardCharsets.UTF_8;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.spec.InvalidKeySpecException;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.ZoneId;
import java.util.Base64;
import java.util.Spliterators;
import java.util.concurrent.ThreadFactory;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

import org.json.JSONArray;
import org.json.JSONObject;

import xyz.hydar.bmc.AMFService.NKVerifyException;

public class Util{
	public static final ThreadFactory TFAC;//'conditional compile' for 19+
	static{
		ThreadFactory tmp;
		try {
			Method meth=Thread.class.getMethod("ofVirtual");
			Object threadBuilder=meth.invoke(null);
			Class<?> builderClass=meth.getReturnType();
			builderClass.getMethod("name",String.class,long.class)
				.invoke(threadBuilder,"client-vthread-",0);
			tmp=(ThreadFactory)builderClass
					.getMethod("factory")
					.invoke(threadBuilder);
			System.out.println("Using vthread factory");
		}catch(IllegalAccessException | InvocationTargetException | NoSuchMethodException e) {
			System.out.println("Using normal thread factory");
			tmp=Thread::new;
		}
		TFAC=tmp;
	}
	public static boolean isChristmas() {
		var ldt = LocalDateTime.now(ZoneId.of("America/New_York"));
		return (ldt.getMonth() == Month.NOVEMBER && ldt.getDayOfMonth() > 28) ||
				ldt.getMonth() == Month.DECEMBER || 
				(ldt.getMonth() == Month.JANUARY && ldt.getDayOfMonth() < 3);
	}
	 public static String hash(String input){
		 try{
			 MessageDigest md = MessageDigest.getInstance("SHA3-256");
			 byte[] encodedhash = md.digest(input.getBytes(UTF_8));
			 return Base64.getEncoder().encodeToString(encodedhash);
		 }catch(NoSuchAlgorithmException nsae){
			 throw new RuntimeException(nsae); 
		 }
	 }
	 public static boolean verify(String input, String target, String username) {
		 return MessageDigest.isEqual(hash(username+input).getBytes(), target.getBytes());
	 }
	 public static boolean verifyPW(String input, String target, String salt) {
		 if(salt.isBlank())return false;
		 return MessageDigest.isEqual(hashPW(input,salt).getBytes(), target.getBytes());
	 }
	 public static String hashPW(String input, String salt){
		 return hashPW(input,Base64.getDecoder().decode(salt));
	 }
	 public static String hashPW(String input, byte[] salt){
		 var spec = new PBEKeySpec(input.toCharArray(), salt, 600000, 256);
		 try{
			 var skf = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
			 return Base64.getEncoder().encodeToString(skf.generateSecret(spec).getEncoded());
		 }catch(NoSuchAlgorithmException | InvalidKeySpecException nsae){
			 throw new RuntimeException(nsae); 
		 }finally {
			 spec.clearPassword();
		 }
	 }
	 public static Iterable<Integer> jIterI(JSONArray array) {
		return (() -> Spliterators.iterator(jStreamI(array).spliterator()));
	}

	public static Iterable<String> jIterS(JSONArray array) {
		return (() -> Spliterators.iterator(jStreamS(array).spliterator()));
	}

	public static Iterable<JSONObject> jIter(JSONArray array) {
		return (() -> Spliterators.iterator(jStream(array).spliterator()));
	}

	public static Stream<JSONObject> jStream(JSONArray array) {
		return IntStream.range(0, array.length()).mapToObj(array::getJSONObject);
	}

	public static IntStream jStreamI(JSONArray array) {
		return IntStream.range(0, array.length()).map(array::getInt);
	}
	public static void sleep(long millis) {
		try {
			Thread.sleep(millis);
		}catch(InterruptedException ie) {
			Thread.currentThread().interrupt();
		}
	}
	public static Stream<String> jStreamS(JSONArray array) {
		return IntStream.range(0, array.length()).mapToObj(array::getString);
	}
	 public static JSONObject blankSave(){
		 return new JSONObject()
			.put("gcash",JSONObject.NULL)
			.put("data",new JSONObject())
			.put("transid",-1)
			.put("active",1.0d)
			.put("glevel",JSONObject.NULL)
			.put("gxp",JSONObject.NULL)
			.put("gnum",JSONObject.NULL);
	 }
	
}