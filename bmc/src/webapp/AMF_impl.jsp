<%@page import="java.util.concurrent.ConcurrentHashMap"%>
<%@page import="java.util.function.Predicate"%>
<%@page import="java.util.UUID"%>
<%@page import="java.util.concurrent.ThreadLocalRandom"%>
<%@page import="java.util.Objects"%>
<%@page import="xyz.hydar.bmc.AMFService"%>
<%@page import="xyz.hydar.bmc.Profile"%>
<%@page import="java.util.Set"%>
<%@page import="java.util.stream.Collectors"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.util.concurrent.atomic.LongAdder"%>
<%@page import="java.util.function.UnaryOperator"%>
<%@page import="xyz.hydar.bmc.Util"%>
<%@page import="xyz.hydar.bmc.AMFService.NKVerifyException"%>
<%@page import="xyz.hydar.bmc.ByteAMF"%>
<%@page import="xyz.hydar.bmc.AMFBodies"%>
<%@page import="xyz.hydar.bmc.FileObjectStore"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.io.IOException"%>
<%@page import="xyz.hydar.bmc.ObjectStore"%>
<%@page import="java.util.regex.Pattern"%>
<%@page import="java.net.http.HttpClient.Redirect"%>
<%@page import="java.net.http.HttpResponse.BodyHandlers"%>
<%@page import="java.net.http.HttpResponse"%>
<%@page import="java.net.URI"%>
<%@page import="java.net.http.HttpRequest.BodyPublishers"%>
<%@page import="java.net.http.*"%>
<%@page import="java.security.NoSuchAlgorithmException"%>
<%@page import="java.security.MessageDigest"%>
<%@page import="java.util.stream.Stream"%>
<%@page import="java.util.stream.IntStream"%>
<%@page import="xyz.hydar.ee.HydarEE.Context"%>
<%@page import="java.util.HexFormat,org.json.*,java.util.List,org.openamf.io.*,org.openamf.*"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" session="false"%>
<%-- 
WIP AMF gateway. make sure to include AMF_utils.jsp and openamf & json-java JARs. 
should connect to database or maybe object storage for accounts
for a list of their commands and return types see 'future_stuff.txt'
--%>
<%
//TODO: consec logins/dailies
%>
<%!
static{
	//VERY DUMB THING TO DO AN UPDATE THAT SHOULD HAPPEN ANYWAYS BUT isnt implemented FIXME:remove
	
	var hydar = xyz.hydar.ee.Hydar.hydars.get(0);
	if(hydar.ee.ctx.getAttribute("done2")==null){
		new Thread(()->{
			try{
				Thread.sleep(100);
				hydar.ee.ctx.setAttribute("done2", 1);
				if(Files.exists(Path.of("../src/webapp/AMF.jsp")))
					hydar.ee.compile(Path.of("../src/webapp/AMF.jsp"));
				hydar.ee.ctx.setAttribute("done2", null);
			}catch(InterruptedException e){
				Thread.currentThread().interrupt();
			}
		}).start();
	}
}
%>
<%!
static class AMFImpl{
	public static boolean DO_NK_AUTH=true;
	private final ObjectStore store;
	static volatile Map<Integer, Integer> neo_store = null;
	static final JSONObject nk_store = new JSONObject();
	static volatile Map<String, Map<Integer, JSONObject>> nk_store_map = null;
	static final JSONObject nk_ach = new JSONObject();
	static volatile Map<Integer,String> premBuildings = null;
	static volatile Map<Integer,Integer> curr_store = null;
	//prem guns and char slots (consumables need to be unique for game to stack them)
	static final Set<String> sas4NotUnique = Set.of("625","725","726","727","728","729","730","748","749","750","751","752","753","754","755","756","757","758","759","760","761","762","763","764");
	static final Map<String, Integer> currID = Map.of("BTD5", 1, "SAS TD", 2, "Battles", 5, "BSM2", 6, "MonkeyCity", 7, "SAS4", 9);
	public AMFImpl(ObjectStore store){
		this.store = store;
	}
	%>
	<%-- STORE/ACHIEVEMENTS --%>
	<%!
	public int getNeoCost(int id, Context ctx){
		synchronized(nk_store){//intended
			if(neo_store == null){
				try{
					Path f = Path.of(ctx.getRealPath("/amf_data/costs.json"));
					neo_store = 
							new JSONObject(Files.readString(f))
							.toMap().entrySet().stream()
							.collect(
								Collectors.toMap(x->Integer.parseInt(x.getKey()), x->(int)x.getValue())
							);
					
				}catch(IOException ioe){
					ioe.printStackTrace();
				}
			}
		}
		return neo_store.getOrDefault(id, Integer.MIN_VALUE);
	}
	public JSONArray getStore(String game, Context ctx){
		if(nk_store.isEmpty()){
			synchronized(nk_store){
				if(curr_store==null){
					try{
						Path c = Path.of(ctx.getRealPath("/amf_data/currencies.json"));
						curr_store = new JSONObject(Files.readString(c))
								.toMap().entrySet().stream()
								.collect(
									Collectors.toMap(x->Integer.parseInt(x.getKey()), x->(int)x.getValue())
								);
						c = Path.of(ctx.getRealPath("/amf_data/premBuildings.json"));
						premBuildings = new JSONObject(Files.readString(c))
								.toMap().entrySet().stream()
								.collect(
									Collectors.toMap(x->Integer.parseInt(x.getKey()), x->(String)x.getValue())
								);
					}catch(IOException ioe){
						ioe.printStackTrace();
					}
				}
				for(String g: Profile.games){
					try{
						Path f = Path.of(ctx.getRealPath("/amf_data/store/" + g.replace(":","") +".json"));
						nk_store.put(g, new JSONArray(Files.readString(f)));
					}catch(IOException ioe){
						ioe.printStackTrace();
					}
				}
			}
		}
		return nk_store.optJSONArray(game);
	}
	public Map<Integer, JSONObject> getStoreMap(String game, Context ctx){
		if(nk_store_map == null){
			synchronized(nk_ach){
				Map<String, Map<Integer,JSONObject>> tmpMap = new HashMap<>();
				for(var g: Profile.games)
					tmpMap.put(g, 
						Util.jStream(getStore(g, ctx))
							.collect(
								Collectors.toMap(x->x.getInt("id"),x->x)
							)
					);
				nk_store_map = Map.copyOf(tmpMap);
			}
		}
		return nk_store_map.get(game);
	}

	%>
	<%-- PROFILE --%>
	<%!
	public Map<?,?> getKoins(String userID, String token){
		verifyNK(userID, token);//so invalid token warning can happen early
		JSONObject profile = Profile.get(userID);
		return Map.of("koins",(double)profile.getInt("hcoins"),"points",(double)profile.getInt("ap"));
	}
	
	public List<Object> buyNeoItems(String userID, String token, String game, List<?> items, Context ctx){
		if(! Profile.games.contains(game) || !currID.containsKey(game))
			return List.of("An error occurred");
		verifyNK(userID, token);
		List<Object> res = new ArrayList<>();
		List<Object> newItems = new ArrayList<>();
		Map<Integer,Integer> itemsToAdd = new HashMap<>();
		Profile.update(userID, x->{
			var cur = x.getJSONObject("currencies");
			for(var item: items){
				if(item instanceof List<?> i){
					int itemID = (int) (double) i.get(0);
					int quantity = (int) (double) i.get(1);
					int cost = getNeoCost(itemID, ctx);
					long change = (long)cost * quantity;
					int old = cur.optInt(game);

					if(quantity<0 || quantity>=1E7){
						newItems.add("Too many items");
					}else if(cost == Integer.MIN_VALUE){
						newItems.add("Selected item does not exist");
					}else if(old >= change){
						cur.put(game, cur.optInt(game) - change);
						itemsToAdd.compute(itemID,(k,v)-> v==null ? quantity : v+quantity);
						newItems.add(new JSONObject()
								.put("cost",change)
								.put("id",itemID)
								.put("quantity",quantity)
							);
					}else {
						newItems.add("Not enough coins to buy");
					}
				}else newItems.add("An error occurred");
				
				//results.add(new ArrayList<>(itemsToAdd.keySet()));
			}//CHECK BSM2 RESP!!!!!
			res.add(cur.opt(game));
			res.add(newItems);
			return x;
		});
		//an integer is your balance, a list contains all the new items
		//??????
		Profile.updateSave(userID, game, x->{
			JSONObject neoInv = x.getJSONObject("neoInventory");
			itemsToAdd.forEach((k,v)->neoInv.put(""+k, neoInv.optInt(""+k) + v));
			return x;
		});
		return res;
	}

	public void logUsername(String userID, String username){
		store.update("usernameLog",x->{
			if(x==null)x=new JSONObject();
			x.put(userID+","+username, 1);
			return x;
		});
	}
	public List<? extends Object> getInventoryV2(String userID, String token, String game, String username,  Context context){
		var v1 = getInventory(userID, token, game, username, context);
		if(v1.isEmpty() || !(v1.get(0) instanceof JSONObject))
			return v1;
		Predicate<JSONObject> notUniq = x-> !"SAS4".equals(game) || sas4NotUnique.contains(""+x.getInt("id"));
		
		var rng = ThreadLocalRandom.current();
		return v1.stream().map(x->(JSONObject)x)
			.flatMap(x->{
				int[] i={0};
				int id = x.getInt("id");
				x.put("tag",premBuildings.getOrDefault(id, "hydar"));
				return !"SAS4".equals(game) ? 
					Stream.of(x.put("uuid",id+"_0")
						) :
					//split stack for all sas4 items, random id's for consumables
					Stream.generate(()->new JSONObject(x.toString())
							.put("quantity",1)
							.put("uuid",id+"_"+(
									notUniq.test(x) ? (i[0]++) :
										Long.toHexString(ThreadLocalRandom.current().nextLong())
									)
								)
							)
						.limit(x.getInt("quantity"));
			}).toList();
	}
	public List<Object> getInventory(String userID, String token, String game, String username,  Context context){
		boolean isHydar = token.startsWith("hyd");
		if(!isHydar){
			logUsername(userID, username);
		}
		verifyNK(userID, token);//so invalid token warning can happen early'
		if(!isHydar){
			Profile.update(userID, x->{
				return x==null ? FileObjectStore.UNCHANGED : x.put("nkUsername", username);
			});
		}
		if(!Profile.games.contains(game))
			return List.of("An error occurred");
		List<Object> res = new ArrayList<>();
		//get items from store table
		var store = getStoreMap(game, context);
		
		var inv = Profile.getSave(userID, game)
				.optJSONObject("inventory");
		if (inv == null || inv == JSONObject.NULL) return List.of();
		inv.toMap()
		.forEach((k,v)->
			res.add(
				new JSONObject(store.get(Integer.parseInt(k)).toString())
					.put("quantity",v)
				)
		);
		return res;
	}
	public void importInventory(String userID, String token, String game, Map<?,?> inventory){
		verifyNK(userID, token);//so invalid token warning can happen early
		Profile.updateSave(userID, game, x->{
			inventory.keySet().stream().mapToInt(q->Integer.parseInt((String)q) + (int)(double)inventory.get(q)).sum();
			x.put("inventory", inventory);
			return x;
		});
	}
	public List<Object> getNeoInventory(String userID, String token, String game){
		if(! Profile.games.contains(game) || !currID.containsKey(game))
			return List.of("An error occurred");
		verifyNK(userID, token);
		List<Object> res = new ArrayList<>();
		Profile.getSave(userID, game)
				.getJSONObject("neoInventory")
				.toMap()
				.forEach((k,v)->res.add(new JSONObject(2).put("id",k).put("quantity",v)));
		return res;
	}
	
	public Map<?,?> buyItems(String userID, String token, List<?> items, Context context){
		List<JSONObject> ret = new ArrayList<>();
		String[] game0 = {null};
		Profile.verifyNK(userID, token);
		Profile.update(userID, x->{
			int coins = x.optInt("hcoins");
			for(var item: items){
				if(item instanceof List<?> newItem){
					int id = (int)(double)newItem.get(0);
					int quantity = (int)(double)newItem.get(1);
					if(quantity<=0 || quantity > 99998) continue;
					String tag = newItem.size()>2 ? (String)newItem.get(2) : "hydar";
					for(var game : Profile.games){
						Map<Integer,JSONObject> store = getStoreMap(game, context);
						var prod = store.get(id);
						int price;
						if(prod!=null && coins >= (price=prod.getInt("salecost") * quantity) && 
								(prod.getInt("maxquantity")==0 || quantity <= prod.getInt("maxquantity"))
								&& (game0[0]==null || game.equals(game0[0]))){
							game0[0]=game;
							coins -= price;
							if(curr_store.containsKey(id) && !"SAS TD".equals(game)){//SAS TD adds ingame
								//these all have maxbuy 0 so no chance of refund
								var cur = x.optJSONObject("currencies", new JSONObject());
								int mult = "BTD5".equals(game) && Util.isChristmas() ? 2 : 1;
								x.put("currencies",cur.put(game, cur.optInt(game) + curr_store.get(id) * quantity * mult));
							}
							ret.add(new JSONObject(prod.toString())
									.put("quantity",quantity)
									.put("uuid",id+"_0")
									.put("tag",tag)
									);
							break;
						}else{
							//add a failure msg? unsure if needed
						}
					}
				}
			}
			return game0[0]==null ? FileObjectStore.UNCHANGED : x.put("hcoins", coins);
		});
		//update, if >maxQuantity refund all of that item
		int[] toRefund = {0};
		var rng = ThreadLocalRandom.current();
		if(game0[0] != null){
			Profile.updateSave(userID, game0[0], save->{
				var inv = save.optJSONObject("inventory", new JSONObject());
				ret.removeIf(x->{
					String id = ""+x.getInt("id");
					int nq = x.getInt("quantity") + inv.optInt(id);
					if(!premBuildings.containsKey(x.getInt("id")) && 
							x.getInt("maxbuyable")!=0 && nq > x.getInt("maxbuyable")){
						toRefund[0] += x.getInt("quantity") * x.getInt("salecost");
						return true;
					}
					//if prem gun, use a consistent ID since they never get consumed
					String uniq = sas4NotUnique.contains(id) ? (""+(nq-1)) : Long.toHexString(rng.nextLong());
					x.put("uuid",id+"_"+uniq);
					inv.put(""+id, nq);
					return false;
				});
				return save.put("inventory",inv);
			});
			if(toRefund[0] > 0){
				Profile.update(userID, x->x.put("hcoins",x.optInt("hcoins")+toRefund[0]));
			}
		}
		return Map.of("success",!ret.isEmpty(),"items",ret);
	}
	public Map<?,?> buyNeoItems_v2(String userID, String token, String game, List<?> items, Context ctx){
		var res = buyNeoItems(userID, token, game, items, ctx);
		for(var o: res)
			if(o instanceof List<?> newItems){
				for(var item: newItems)
					if(item instanceof JSONObject j)
						j.put("uuid","").put("tag","");
				return Map.of("success",true,"items",res);
			}

		return Map.of("success",false);
	}
	public boolean consumePrem_v2(String userID, String token, String game, String uuid){
		if(! Profile.games.contains(game))
			return false;
		verifyNK(userID, token);
		if(!uuid.contains("_"))
			return true;//we don't know what item it is (NK uuid)
		String[] uuid_ = uuid.split("_",2);
		int id = Integer.parseInt(uuid_[0]);
		Profile.updateSave(userID, game, x->{
			//sas4 will try to claim each item 2-5 times in a row
			var consumed = x.optJSONArray("consumed", new JSONArray());
			if(Util.jStreamS(consumed).anyMatch(uuid_[1]::equals))
				return x;
			else if(uuid_[1].length() > 7)
				x.put("consumed",consumed.put(uuid_[1]));
			var inv = x.optJSONObject("inventory", new JSONObject());
			int newQuantity = inv.optInt(""+id)-1;
			if(newQuantity >= 1)
				inv.put(""+id,newQuantity);
			else{
				inv.remove(""+id);
				//claiming over
				if("SAS4".equals(game) && sas4NotUnique.containsAll(inv.keySet()))
					x.remove("consumed");
			}
			return x.put("inventory", inv);
		});
		return true;
	}
	public boolean consumeNeoPrem_v2(String userID, String token, String game, String uuid){
		if(! Profile.games.contains(game) || !currID.containsKey(game))
			return false;
		verifyNK(userID, token);
		//wipe inv since this only happens in bmc, where the "neo prems" are always consumed instantly
		Profile.updateSave(userID, game, x->x.put("neoInventory", new JSONObject()));
		return true;
	}
	public Map<?,?> getNeoInventory_v2(String userID, String token, String game){
		var inv = getNeoInventory(userID, token, game);
		for(var item: inv)
			if(item instanceof JSONObject j)
				j.put("uuid","").put("tag","");
		return Map.of("success",true,"items",inv);
	}
	public Map<?,?> getBalance(String userID, String token, String game){
		if(! Profile.games.contains(game) || !currID.containsKey(game))
			return Map.of();
		verifyNK(userID, token);
		return Map.of("currid", currID.get(game),
				"currency",
					Profile.get(userID).getJSONObject("currencies").optInt(game)
				);
	}
	public Map<?,?> getClan(String userID){
		int clan = Profile.getClanIndex(userID);
		return Map.of("clan",Profile.clans.get(clan),"id",clan);
	}
	public Map<?,?> getClanV2(String userID){
		int clan = Profile.getClanIndex(userID);
		return Map.of("name",Profile.clans.get(clan),"id",clan);
	}
	public Map<?,?> getAvatar(String userID){
		return Map.of("avatar",
				Profile.get(userID).optString("avatar", "nk-monkey.png")
			);
	}
	public Object setClan(String userID, String token, int clan){
		verifyNK(userID, token);
		Profile.update(userID,x->x.put("clan",clan));
		return null;
	}
	public Object setAvatar(String userID, String token, String avatar){
		verifyNK(userID, token);
		if(!Profile.avatars.matcher(avatar).matches())
			return null;
		Profile.update(userID,x->x.put("avatar",avatar));
		return null;
	}
	public Map<?,?> getCurrency(String userID, String token, String game, double amount, String source, String message){
		if(! Profile.games.contains(game))
			return Map.of("bal",0);
		verifyNK(userID, token);
		
		return Map.of("bal",
			Profile.update(userID, x->{
				var cur = x.getJSONObject("currencies");
				cur.put(game, cur.optInt(game) + (int)amount);
				return x;
			}).getJSONObject("currencies").optInt(game)
		);
	}
	public void verifyNK(String userID, String token){
		if(DO_NK_AUTH) Profile.verifyNK(userID, token);
		else if(token.length()<30)throw new AMFService.NKVerifyException();
	}

	public static List<?> setAchievement(String userID, String token, String game, double ach_id, double perc, Context ctx){
		if(!Profile.games.contains(game))return null;
		Path achDataPath = Path.of(ctx.getRealPath("/amf_data/ach"));
		return Profile.setAchievement(userID, token, game, ach_id, perc, achDataPath);
	}
	public static JSONArray getAchievements(String game, Context ctx){
		if(!Profile.games.contains(game))return null;
		Path achDataPath = Path.of(ctx.getRealPath("/amf_data/ach"));
		return Profile.getAchievements(game, achDataPath);
	}
	public static JSONArray getMyAchievements(String game, String userID, JSONObject allAchData){
		return Profile.getMyAchievements(game, userID, allAchData);
	}

	%>
	<%-- SAVE --%>
	<%!

	public static Object getSaveData(String userID, String game){
		return game.equals("MonkeyCity") ? null : Profile.getSave(userID, game).get("save");
	}

}
 %>
 <%!
 
 %>