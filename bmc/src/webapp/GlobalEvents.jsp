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
%> 
<%  
response.resetBuffer(); 
session.invalidate();
var MD=MessageDigest.getInstance("MD5"); 
var HEX = HexFormat.of();
long now = System.currentTimeMillis();

if(request.getMethod().equals("POST")){  
	String s=new String(request.getInputStream().readAllBytes(),StandardCharsets.UTF_8);
	store.update(List.of("globalEvents"), global_->{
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
				if(d==null||now-d>24*3600*1000){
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
						events.forEach((x,v)->currs.put(x, global.optInt(x)));
						resp.put("wallet",new JSONObject(1).put("currencies",currs));
						break;
					case "update":
						var rng = ThreadLocalRandom.current();
						jData.getJSONObject("currencies").toMap()
							.forEach((x,v)->{
								if(events.containsKey(x) && v instanceof Number q)
									global.put(x,global.optInt(x) + (int)Math.abs(q.doubleValue()*rng.nextDouble(800,1200)));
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