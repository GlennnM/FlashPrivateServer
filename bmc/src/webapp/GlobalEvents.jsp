<%@page import="java.util.concurrent.atomic.AtomicLong"%>
<%@page import="java.util.concurrent.ConcurrentLinkedQueue"%>
<%@page import="java.util.concurrent.TimeUnit"%>
<%@page import="xyz.hydar.bmc.Util"%>
<%@page import="java.util.concurrent.atomic.AtomicInteger"%>
<%@page import="java.util.concurrent.ThreadLocalRandom"%>
<%@page import="java.util.Collections"%>
<%@page import="java.util.concurrent.CopyOnWriteArrayList"%>
<%@page import="xyz.hydar.bmc.Profile"%>
<%@page import="xyz.hydar.bmc.FileObjectStore"%>
<%@page import="java.util.concurrent.ConcurrentHashMap"%>
<%@page import="java.io.UnsupportedEncodingException"%>
<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
    pageEncoding="ISO-8859-1"%> 
<%@ page import="javax.sql.*,javax.naming.InitialContext,javax.servlet.http.*,javax.servlet.*"%>
<%@ include file="Create_SKU.jsp"%>  

<%!
private static final Map<String,JSONObject> events = new ConcurrentHashMap<>();
static volatile FileObjectStore store;
private final static Map<Integer,String> sku_url = Map.of(14,"/9a0a8254da299947492b4e1eb15291f1.json");
private final static Map<Integer,String> sku_sig = Map.of(14,"67779F6C9E2B50DD");
 private static final Map<Integer,Long> SKU_UPDATE_MAP = new ConcurrentHashMap<Integer,Long>();
static record SmoothUpdate(AtomicInteger time, String event, int score){}
 public static final ConcurrentLinkedQueue<SmoothUpdate> scoreUpdates = new ConcurrentLinkedQueue<>();
//public static final ScheduledExecutorService smoother = Executors.newSingleThreadScheduledExecutor(Util.TFAC);
public static final AtomicLong lastSmoothAt = new AtomicLong(System.currentTimeMillis());
%>
<%
if(store==null){
	synchronized(Profile.class){
		try{
			String storeLocation = request.getServletContext().getInitParameter("STORE_LOCATION");
			store = FileObjectStore.of(Path.of(storeLocation));
			Profile.store = store;
		}catch(IOException ioe){
			throw new RuntimeException(ioe);
		}
	}
}
long now = System.currentTimeMillis();
lastSmoothAt.accumulateAndGet(now, (old,now_)->{
	int t = (int) (now-old)/10000;
	if(t==0)
		return old;
	Map<String,Integer> acc = new HashMap<>();
	var ia = scoreUpdates.iterator();
	for(var x: (Iterable<SmoothUpdate>)(()->ia)){
		String e = x.event();
		int n = x.time().addAndGet(-t);
		int q = x.score() * Math.min(n+t, t);
		if(n <= 0)
			ia.remove();
		var rng = ThreadLocalRandom.current();
		acc.compute(e, (e_,v)->(v==null?0:v)+(int)Math.abs(q*rng.nextDouble(0.8,1.2)));
	}
	store.update("globalEvents",global_->{
		JSONObject global = global_==null ? new JSONObject() : global_;
		acc.forEach((e, q)->global.put(e, global.optLong(e) + q));
		return global;
	});
	return old + t*10000;
});
%> 
<%  
response.resetBuffer(); 
session.invalidate();
var MD=MessageDigest.getInstance("MD5"); 
var HEX = HexFormat.of();

if(request.getMethod().equals("POST")){  
	String s=new String(request.getInputStream().readAllBytes(),StandardCharsets.UTF_8);
	store.update("globalEvents", global_->{
		boolean unchanged=true;
		JSONObject global = global_==null ? new JSONObject() : global_;
		try{
			response.setHeader("Content-Type","application/json");
			var json = new JSONObject(s);
			var auth = json.getJSONObject("auth"); 
			var data = json.getString("data");
			var sig=json.getString("sig");
			int skuID=auth.getInt("skuID");
			MD.update(sku_sig.get(skuID).getBytes());
			MD.update(data.getBytes(StandardCharsets.UTF_8));
			byte[] theMD5digest = MD.digest();
			if(!Arrays.equals(HEX.parseHex(sig),theMD5digest)){
				throw new UnsupportedEncodingException();
			}
			SKU_UPDATE_MAP.compute(skuID,(id, d)->{
				if(d==null||now-d>1*3600*1000){
					try{ 
						byte[] sku_enc=request.getServletContext().getResourceAsStream(sku_url.get(skuID)).readAllBytes();
						String data3=decrypt(sku_enc);
						var tmp = new JSONObject(data3.substring(data3.indexOf("{")));
						var sku_real=new JSONObject(tmp.getString("data"));
						events.clear();
						js(sku_real.getJSONObject("settings").getJSONArray("events"))
							.filter(x->"GlobalEvent".equals(x.get("type")))
							.forEach(x->events.put(x.getString("id"),x));
					}catch(Exception e2){
						throw new RuntimeException(e2);
					}
					return now;
				}
				return d;
			});
			//SKU LOAD DONE
			
			
			var resp = new JSONObject();
			switch(skuID){
		//case 'anything else': authenticate
			case 14:
				var jData = new JSONObject(data);
				int userID = Integer.parseInt(jData.optString("userID","-1"));
				//String eventID = jData.optString("leaderboardID",""); 
				
				switch(request.getParameter("a")){
					case "balances":
						var currs = new JSONObject();
						events.forEach((x,v)->currs.put(x, global.optLong(x)));
						resp.put("wallet",new JSONObject(1).put("currencies",currs));
						break;
					case "update":
						var rng = ThreadLocalRandom.current();
						jData.getJSONObject("currencies").toMap()
							.forEach((x,v)->{
								if(events.containsKey(x) && v instanceof Number q)
									scoreUpdates.add(new SmoothUpdate(new AtomicInteger(100), x, q.intValue()));
									//global.put(x,global.optInt(x) + (int)Math.abs(q.doubleValue()*rng.nextDouble(800,1200)));
							});
						unchanged=false;
						break;
				}
				break;
			default:
				break;
			}
			response.resetBuffer();
			String retData=resp.toString();
			JSONObject ret3 = new JSONObject();
			ret3.put("error",JSONObject.NULL);
			ret3.put("data",retData);
			byte[] test2=(sku_sig.get(skuID)+retData).getBytes(StandardCharsets.UTF_8);
			ret3.put("sig",HEX.formatHex(MD.digest(test2)));
			out.print(ret3);
		}catch(Exception e){
			e.printStackTrace();
			response.setHeader("Content-Type","text/plain");
			response.sendError(500);
			out.print("""
			{"error":{"type":"ERR_PAYLOAD_INVALID","further":3,"bie":false,"details":{"reason":"%s","fix":"An internal error occured"}},"data":null,"sig":"error"}""".formatted(e.getClass().getName()));
			//e.printStackTrace();
		}
		return unchanged ? FileObjectStore.UNCHANGED : global;
	});
}else{
%><html><body>
the thing you were looking for wasnt there or something


</body></html>
<%}%>