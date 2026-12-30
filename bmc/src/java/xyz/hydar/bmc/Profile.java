package xyz.hydar.bmc;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpClient.Redirect;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Base64;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ThreadLocalRandom;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicLong;
import java.util.concurrent.atomic.LongAdder;
import java.util.function.UnaryOperator;
import java.util.regex.Pattern;
import java.util.stream.IntStream;

import org.json.JSONArray;
import org.json.JSONObject;
import org.openamf.AMFBody;
import org.openamf.AMFMessage;

import xyz.hydar.bmc.AMFService.NKVerifyException;

public class Profile {
	public static volatile ObjectStore store;
	public static final Pattern usernames = Pattern.compile("[\\w\\-_][\\w\\-_ ]{0,18}[\\w\\-_]");
	public static final Pattern avatars = Pattern.compile("[\\w\\-.]{1,27}");
	public static final List<String> avatarURLs = List.of(
			"btd5_bomb.png","btd5_boomerang.png","btd5_dart.png","btd5_glue.png","btd5_ice.png","btd5_mortar.png","btd5_tack.png","nk_monkey.png","1-BSM_Face.png","1-zombiehead.png","2-assaultrifle.png","2-cartoonzombie.png","2-sniperprone.png","3-knightelite.png","3-shovelman.png","3-ZombieMonkey.png","4-drillerbunny.png","4-pistolangel.png","4-trekmonkey.png","5-btdheli.png","5-buccaneer.png","5-happygun.png","6-kiwixray.png","6-runnerzombie.png","6-SAS_Tentacle.png","7-8bitmonkey.png","7-dartling.png","7-wizard.png","8-monkeyryu.png","8-SASMonkey.png","8-sumo.png","9-femalerogue.png","9-huntordie.png","10-dartlingfullauto.png","10-DestructoTruck.png","10-hotmonkey.png","11-angeleyes.png","11-bionicboomer.png","12-panicknight.png","12-shottiesas.png","12-zombie4.png","13-orcbaneknight.png","13-sasmonkey.png","14-femalemage.png","14-ztpbillybob.png","15-angrysquirrel.png","15-BTD_Dart.png","15-countersnipe.png","16-devastator.png","16-kiwislice.png","17-50cal.png","17-boombot.png","18-knightcastle.png","18-screamer.png","19-hereling.png","19-sassoldier.png","20-BTD_Survival.png","20-classicsniper.png","20-malefighter.png","21-comboverzombie.png","21-llod-bouncer.png","22-masterair.png","22-meganthefox.png","23-btdapache.png","23-oni.png","24-classicbuccaneer.png","24-shotgunman.png","25-braveheart.png","25-masterfire.png","26-rocketangel.png","26-scaredghost.png","27-monkeyace.png","28-preacher.png","29-plasmamonkey.png","30-gunspotlight.png","30-robomonkey.png","30-terminatormonkey.png","31-bloater.png","32-sabotageninja.png","33-moonshiner.png","34-miamininja.png","35-battleblocks.png","35-comicbookace.png","36-flyingboombot.png","37-fireyrig.png","38-classicsupermonkey.png","39-potionpanic.png","39-runandgun.png","40-burningcity.png","40-zomg.png","41-cthulu.png","41-hunt-or-die-again.png","42-dennis.png","42-postapoc.png","42-redorc.png","43-dr-hulk.png","43-sas-detail.png","44-orc.png","44-superabove.png","45-batmonkey.png","45-tank-angel.png","46-midnight.png","47-laserdash.png","50-wicker.png"
	);
	public static final String[] levelTitles = {
			"N/A","Newbie","Grasshopper","Initiate","Adept","Mantis","Crane","Viper","Tiger","Monkey","Proficient","Skilled","Master","Venerable Master","Kiwi Initiate","Kiwi Adept","Kiwi Disciple","Kiwi White Belt","Kiwi Orange Belt","Kiwi Brown Belt","Kiwi Black Belt","Kiwi Master","Kiwi Lord","Kiwi Transcendent","Drunken Master","Red Dragon","Phoenix","Ninja Initiate","Ninja Adept","Ninja Disciple","White Ninja","Grey Ninja","Unseen Ninja","Ninja Master","Ninja Lord","Lord of Shadows","Lord of Fire","Lord of Ice","Lord of Storms","High Lord","Disciple of Sun","Avatar of Sun","Clan Master","Master of Whispers","Master of Blades","Master of Flame","Master of Iron","Master of Steel","High Master","Master of Masters","Lord of Masters","King of Masters","Supreme Master","Grand Master","Ultimate Master","Super Ultimate Grand Master","Ascended Kiwi","River Spirit","Mountain Spirit","Sky Spirit"
	};
	public static final int[] levelCutoffs = {0,50,100,150,200,250,325,400,500,600,750,900,1100,1300,1500,1700,1900,2100,2300,2500,2800,3100,
			3400,3700,4000,4400,4800,5200,5600,6000,6500,7000,7500,8500,9700,11000,12700,14500,16500,18500,20500,22500,24500,26500,
			28500,30500,32500,34500,36500,38500,40500,42500,44500,46500,48500,50500,53000,55500,58000};
	public static final List<String> clans = List.of("Black Cobras","Blue Wolves", "Dark Matter","Falcons","Iron Phoenix","Night Jackals","Red Storm","Scorpions","Shining Blade","The Watchers","Thunderbolts","White Tigers","XIII","Scorpions","Scorpions","Scorpions");
	public static final List<String> uniqueClans = List.of("Black Cobras","Blue Wolves", "Dark Matter","Falcons","Iron Phoenix","Night Jackals","Red Storm","Scorpions","Shining Blade","The Watchers","Thunderbolts","White Tigers","XIII");

	static final JSONObject nk_ach = new JSONObject();
	public static final Set<String> games = Set.of("Battle Blocks Defense","Battle Panic","Battles","BSM2","BTD4","BTD5","Fortress: Destroyer","MonkeyCity","SAS TD","SAS3","SAS4","Tower Keepers");
	public static final Map<String, AtomicLong> loginFails = new ConcurrentHashMap<>();
	public static final AtomicLong lastResetLogins = new AtomicLong(System.currentTimeMillis());
	static final SecureRandom rng=new SecureRandom();
	static final ZoneId UTC = ZoneId.of("Z");
	static final AtomicLong ZERO = new AtomicLong();
	static final DateTimeFormatter HHMMSS = DateTimeFormatter.ofPattern("HH:mm:ss");
	public static void setStore(ObjectStore store) {
		Profile.store = store;
	}
	public static JSONObject get(String userID){
		return update(userID, x->FileObjectStore.UNCHANGED);
	}
	public static JSONObject update(String userID, UnaryOperator<JSONObject> update){
		var ret = new JSONObject[1];
		store.update(List.of("amf", userID, "info"),x->{
			if(x==null){
				x = blank(userID);
			}
			if(!x.has("currencies"))
				x.put("currencies", new JSONObject());
			var res = update.apply(x);
			ret[0] = res == FileObjectStore.UNCHANGED ? x : res;
			return res;
		});
		return ret[0];
	}
	public static JSONObject updateSave(String userID, String game, UnaryOperator<JSONObject> update){
		if(! Profile.games.contains(game))
			return new JSONObject().put("save",JSONObject.NULL);
		var ret = new JSONObject[1];
		store.update(List.of("amf", userID, game, "save"),x->{
			if(x==null){
				x = new JSONObject().put("save", JSONObject.NULL)
						.put("neoInventory", new JSONObject())
						.put("inventory", JSONObject.NULL)
						.put("lastSaved", System.currentTimeMillis());
			}
			var res = update.apply(x);
			ret[0] = res == FileObjectStore.UNCHANGED ? x : res;
			return res;
		});
		return ret[0];
	}
	public static JSONObject getSave(String userID, String game){
		return updateSave(userID, game, x->FileObjectStore.UNCHANGED);
	}
	public static Double setSaveOffset(String userID, String token, String game, int nkid){
		verifyNK(userID, token);
		return updateSave(userID, game, x->{
			//account for nk only increasing id by 1 on resync
			int hTID = (int)x.optJSONObject("save", new JSONObject()).optDouble("transid");
			int hOffset = hTID - nkid;
			x.getJSONObject("save").put("transid", nkid);
			if(hOffset!=0)
				x.put("offset", hTID - nkid);
			return x;
		}).getJSONObject("save").getDouble("transid");
	}
	public static Double saveData(String userID, String token, String game, Map<?,?> data){
		int transid = (int) (double) data.get("transid");//xd
		verifyNK(userID, token);
		return updateSave(userID, game, x->{
			var save = x.optJSONObject("save", new JSONObject());
			int hTID = (int)save.optDouble("transid", -1d);
			int hOffset = x.optInt("offset");
			//TODO: does hOffset need to be used at all? the client will use the lower one
			if((save==null || save == JSONObject.NULL || transid >= (hTID /*+ hOffset*/)) 
					//&& !Objects.equals(save.get("data"), data.get("data"))
					){
				x.put("save", new JSONObject(data).put("transid", Math.max(transid, hTID+1)))
					.put("lastSaved", System.currentTimeMillis());
			}
			return x;
		}).getJSONObject("save").getDouble("transid");
	}
	 public static boolean isNKToken(String userID, String token){
			try{
				HttpClient client = HttpClient.newBuilder().followRedirects(Redirect.NORMAL).build();
				AMFMessage nkAuth = new AMFMessage();
				var serializer = ByteAMF.serializer();
				nkAuth.addBody(new AMFBody("user.get_koins", "/2", List.of(userID, token), AMFBody.DATA_TYPE_ARRAY));
				serializer.serialize(nkAuth);
				byte[] amfPayload = serializer.get();
				HttpRequest req = HttpRequest.newBuilder()
						.header("Content-Type", "x-amf")
						.POST(BodyPublishers.ofByteArray(amfPayload))
						.uri(URI.create("https://mynk.ninjakiwi.com/gateway"))
						.build();
				Thread.sleep(2000);
				HttpResponse<byte[]> amfResponse = client.send(req, BodyHandlers.ofByteArray());
				if(amfResponse.statusCode() != 200)
					return false;
				AMFBodies bodies = AMFBodies.from(amfResponse.body());
				AMFBody b = bodies.iterator().next(); 
				if(b.getTarget().contains("onStatus") )
					return false;
				b = bodies.iterator().next(); 
				if(b.getTarget().contains("onStatus") 
				|| !(b.getValue() instanceof Map<?,?> koin) 
				|| !koin.containsKey("koins"))
					return false;
			}catch(Exception e){
				e.printStackTrace();
				return false;
			}
			return true;
		}

	public static boolean verifyFromProfile(String userID, String password, JSONObject profile, boolean isLogin) {
		 var hydarPW = profile.optString("password");
		 boolean verifiedOld = false;
		 if(hydarPW.isBlank() || 
				 !(
				(verifiedOld=Util.verify(password, hydarPW, profile.getString("hydarUsername")))
				||(Util.verifyPW(password, hydarPW, profile.optString("salt")))
				 )) {
			 if(isLogin)
				 Profile.addLoginFail(userID);
			 throw new NKVerifyException(isLogin?"Username or password incorrect":"Password verification failed");
		 }if(verifiedOld){
			 var salt = new byte[16];
			 Profile.rng.nextBytes(salt);
			 profile.put("salt", Base64.getEncoder().encodeToString(salt))
					 .put("password", Util.hashPW(password,salt));
		}
		return verifiedOld;
	}
	private static long addLoginFail(String userID) {
		 lastResetLogins.accumulateAndGet(System.currentTimeMillis(), (prev, now)->{
			 int m1 = LocalDate.ofInstant(Instant.ofEpochMilli(prev), UTC).getMonthValue();
			 int m2 = LocalDate.ofInstant(Instant.ofEpochMilli(now), UTC).getMonthValue();
			 if(m1 != m2)
				 loginFails.clear();
			 return now;
		 });
		 return loginFails.computeIfAbsent(userID, x->new AtomicLong()).incrementAndGet();
	}
	 private static long getLoginFails(String userID) {
		return loginFails.getOrDefault(userID, ZERO).get();
	 }
	 public static String getLevelTitle(int level) {
		 return levelTitles[level];
	 }
	 public static int getLevel(int ap) {
		 int lvl = Arrays.binarySearch(levelCutoffs, ap);
		 return (lvl<0 ? -(lvl + 2) : lvl) + 1;
	 }
	 public static JSONObject blank(String userID){
		 return new JSONObject()
			.put("hydarUsername",JSONObject.NULL)
			.put("userID",JSONObject.NULL)
			.put("hydarUserID",JSONObject.NULL)
			.put("nkToken",JSONObject.NULL)
			.put("hydarToken",JSONObject.NULL)
			.put("avatar","nk_monkey.png")
			.put("clan",ThreadLocalRandom.current().nextInt(uniqueClans.size()))
			.put("timeCreated", System.currentTimeMillis())
			.put("ap",0)
			.put("hcoins",0)
			.put("currencies", new JSONObject())
			.put("following", new JSONArray())
			.put("friends", new JSONArray());
	 }
	 public static JSONObject linkNewNK(String username, String email, String password,String password2, String nkUserID, String token) {
		//if we don't save NK token, how does game determine which one to use???
		 //--> always use hashed NK token
		 //--> logging out of linked NK account will also log you out of hydar account
		 //--> logging in from hydar will use the hydar token, and not log you in on NK
		 verifyNK(nkUserID, token);
		 if(!isValid(username))throw new NKVerifyException("Username contains bad characters or length");
		 if(password.length()<8)throw new NKVerifyException("Password must be at least 8 characters");
		 if(!password.equals(password2))throw new NKVerifyException("Passwords do not match");
		 var success = new AtomicBoolean();
		 updateIndex(x->{
				if(x.has(username) || x.has(username.toLowerCase()))
					throw new NKVerifyException("Username taken");
				if(x.toMap().values().stream().anyMatch(nkUserID::equals))
					throw new NKVerifyException("Already linked");
				x.put(username, nkUserID);
				x.put(username.toLowerCase(), nkUserID);
				success.setOpaque(true);
				return x;
		});
		 if(!success.getOpaque())throw new NKVerifyException("Link failure");
		 //set uid in index to nkuserid
		 byte[] salt = new byte[16];
		 rng.nextBytes(salt);
		 var profile = update(nkUserID, x->{
			 return x.put("hydarUserID", nkUserID)
					 .put("password", Util.hashPW(password, salt))
					 .putOpt("email", (email!=null && email.trim().length() != 0) ? email : null)
					 .put("salt", Base64.getEncoder().encodeToString(salt))
					 .put("hydarToken", newToken())
					 .put("hydarUsername", username);
		 });
		 return new JSONObject()
				 .put("id", profile.get("hydarUserID"))
				 .put("token", profile.get("hydarToken"))
				 .put("username", profile.get("hydarUsername")); 
	 }
	 public static JSONObject registerNew(String username, String email, String password, String password2) {
		 var success = new AtomicBoolean();
		 //TODO: make email unique
		 if(!isValid(username))throw new NKVerifyException("Username contains bad characters or length");
		 if(password.length()<8)throw new NKVerifyException("Password must be at least 8 characters");
		 if(!password.equals(password2))throw new NKVerifyException("Passwords do not match");
		 Util.sleep(1500);
		 var uid = updateIndex(x->{
			if(x.has(username) || x.has(username.toLowerCase()))
				throw new NKVerifyException("Username taken");
			long maxUID = x.toMap().values().stream()
					.mapToLong(id->Long.parseLong((String)id)).max().orElse((int)1E8);
			maxUID = Math.max((int)1E8, maxUID);
			x.put(username, ""+(maxUID+1));
			x.put(username.toLowerCase(), ""+(maxUID+1));
			
			success.setOpaque(true);
			return x;
		 }).optString(username);
		 if(!success.getOpaque())throw new NKVerifyException();
		 var profile = update(uid, x->{
			 byte[] salt = new byte[16];
			 rng.nextBytes(salt);
			 return x.put("hydarUserID", uid)
					 .putOpt("email", (email!=null && email.trim().length() != 0) ? email : null)
					 .put("password", Util.hashPW(password,salt))
					 .put("salt", Base64.getEncoder().encodeToString(salt))
					 .put("hydarToken", newToken())
					 .put("hydarUsername", username);
		 });
		 return new JSONObject()
				 .put("id", profile.get("hydarUserID"))
				 .put("token", profile.get("hydarToken"))
				 .put("username", profile.get("hydarUsername"));
	 }
	 public static boolean addFriend(String userID, String token, String friend) {
		 verifyNK(userID, token);
		 boolean[] success = {true};
		 var friendID = getIndex().optString(friend.toLowerCase());
		 if(friendID.isEmpty() )throw new NKVerifyException("User not found, make sure they have a Hydar username");
		 if(friendID.equals(userID))throw new NKVerifyException("User cannot be yourself");
		 update(friendID, x->{
			 var following = x.optJSONArray("following", new JSONArray());
			 var friends = x.optJSONArray("friends", new JSONArray());
			 var followers = x.optJSONArray("followers", new JSONArray());
			 int followIndex = IntStream.range(0, following.length())
			    .filter(i -> following.getString(i).equals(userID))
			    .findFirst().orElse(-1);
			 if(followIndex >= 0) {
				 friends.put(userID);
				 following.remove(followIndex);
			 }else if(!Util.jStreamS(friends).anyMatch(userID::equals)){
				 if(!Util.jStreamS(followers).anyMatch(userID::equals))
					 followers.put(userID);
				 else success[0]=false;
			 }else success[0]=false;
			 return x.put("following",following).put("friends",friends).put("followers",followers);
		 });
		 update(userID, x->{
			 var following = x.optJSONArray("following", new JSONArray());
			 var friends = x.optJSONArray("friends", new JSONArray());
			 var followers = x.optJSONArray("followers", new JSONArray());
			 int followIndex = IntStream.range(0, followers.length())
			    .filter(i -> followers.getString(i).equals(friendID))
			    .findFirst().orElse(-1);
			 if(followIndex >= 0) {
				 friends.put(friendID);
				 followers.remove(followIndex);
			 }else if(!Util.jStreamS(friends).anyMatch(friendID::equals)){
				 if(!Util.jStreamS(following).anyMatch(friendID::equals))
					 following.put(friendID);
				 else success[0]=false;
			 }else success[0]=false;
			 return x.put("following",following).put("friends",friends).put("followers",followers);
		 });
		 //TODO: how get from username to an ID if not on hydar?
		 //-->when getInventory called, create thing, then change profile methods to use other methods of verifying hydar
		 //-->no, just require hydar login to add friend
		 return success[0];
	 }
	 public static int getClanIndex(String userID) {
		return get(userID).optInt("clan",ThreadLocalRandom.current().nextInt(uniqueClans.size()));
	}
	 public static String getClan(String userID) {
		 return uniqueClans.get(getClanIndex(userID));
	 }
	 //remove ava and clan sync(not needed now)
	 public static boolean changeClan(String userID, String token, int newClan) {
		 verifyNK(userID, token);
		 if(newClan>=0 && newClan<17) {
			update(userID, x->x.put("clan", newClan));
		 	return true;
		 }
		 return false;
	 }

	 public static boolean changeAvatar(String userID, String token, String avatar) {
		 verifyNK(userID, token);
		 if(avatars.matcher(avatar).matches()) {
			update(userID, x->x.put("avatar", avatar));
		 	return true;
		 }
		 return false;
	 }
	 public static void changeEmail(String userID, String token, String newEmail) {
		verifyNK(userID, token);
		update(userID, x->{
			 if(!x.has("hydarUserID") || x.get("hydarUserID") == JSONObject.NULL || x.getString("hydarUserID").isEmpty())
				 throw new NKVerifyException("Hydar login required for this");
			return x.put("email", newEmail);
		 });
	 }
	 public static String changePassword(String userID, String password, String token, String newPassword) {
		 if(newPassword.length()<8)throw new NKVerifyException("Password must have at least 8 characters");
		 Util.sleep(500);
		 verifyNK(userID, token);
		 //on client: if token same -> failed
		 return update(userID, x->{
			 if(!x.has("hydarUserID") || x.get("hydarUserID") == JSONObject.NULL || x.getString("hydarUserID").isEmpty())
				 throw new NKVerifyException("Hydar login required for this");
			 verifyFromProfile(userID, password, x, false);
			 var newPW = Util.hashPW(newPassword, x.getString("salt"));
			 return x.put("password", newPW)
					 .put("hydarToken", newToken());
		 }).getString("hydarToken");
	 }
	 public synchronized static JSONObject changeUsername(String username, String password, String token, String newUsername) {
		 var uid = getIndex().optString(username);
		 if(uid.isEmpty())throw new NKVerifyException("User not found");
		 if(username == null || !isValid(newUsername))throw new NKVerifyException("Invalid username");
		 if(getIndex().has(newUsername) || getIndex().has(newUsername.toLowerCase()))
			 throw new NKVerifyException("Already taken");
		 Util.sleep(500);
		 //if(!token.startsWith("hyd"))throw new NKVerifyException("Hydar login required for this");
		 verifyNK(uid, token);
		 var newUser = update(uid, x->{
			 if(!x.has("hydarUserID") || x.get("hydarUserID") == JSONObject.NULL || x.getString("hydarUserID").isEmpty())
				 throw new NKVerifyException("Hydar login required for this");
			 verifyFromProfile(uid, password, x, false);
			 var salt = new byte[16];
			 Profile.rng.nextBytes(salt);
			 x.put("salt", Base64.getEncoder().encodeToString(salt));
			 var newPW = Util.hashPW(password,x.getString("salt"));
			 //var newPW = Util.hash(newUsername+password);
			 return x.put("hydarUsername", newUsername)
					 .put("password",newPW)
					 .put("hydarToken", newToken());
		 });
		updateIndex(x->{
			x.remove(username);
			x.remove(username.toLowerCase());
			x.put(newUsername, uid);
			x.put(newUsername.toLowerCase(), uid);
			return x;
		});
		 return new JSONObject(2).put("username",newUser.getString("hydarUsername"))
				 .put("token",newUser.getString("hydarToken"));
	 }
	 public static JSONObject login(String username, String password) {
		 if(username == null)throw new NKVerifyException("User or password incorrect");
		 var uid = getIndex().optString(username);
		 if(uid.isEmpty())
			 throw new NKVerifyException("Can't find user");
		 long fails = getLoginFails(uid);
		 if(fails > 100)
			 throw new NKVerifyException("Too many logins, wait a month or contact support at hydar dot xyz");
		 var profile = Profile.update(uid, x->{
			 Util.sleep(fails < 5 ? 500 : fails < 20 ? 5000 : 15000);
			 return verifyFromProfile(uid, password, x, true) ? FileObjectStore.UNCHANGED : x;
		});
		 return new JSONObject()
				 .put("id", profile.get("hydarUserID"))
				 .put("token", profile.get("hydarToken"))
				 .put("username", profile.get("hydarUsername"));
		 
		 //if(Util.hash(username+password).equals())
	 }
	 public static String newToken() {
		 byte[] token = new byte[16];
		 rng.nextBytes(token);
		 return "hyd"+HexFormat.of().formatHex(token)+"r";
	 }
	 public static boolean isValid(String username) {
		 return username!=null && usernames.matcher(username).matches() && username.length() < 32;
	 }
	 public static JSONObject getIndex() {
		 return updateIndex(x->x==null?new JSONObject():FileObjectStore.UNCHANGED);
	 }
	 public static JSONObject updateIndex(UnaryOperator<JSONObject> update) {
		 //separate index for NK, otherwise someone could take your ign?
		 //solution: no adding NK acc as friend, since those usernames can be changed anyways
		return store.update("usernames", x->{
			 if(x==null)x= new JSONObject();
			 return update.apply(x);
		 });
	 }
	 public static boolean isHydarToken(JSONObject profile, String token) {
		 return token!=null && token.length()>30 && token.equals(profile.get("hydarToken"));
	 }
	 public static void verifyNK(String userID, String token){
			String hash = Util.hash(token);
			boolean[] success = {false};
			Long.parseLong(userID);
			
			update(userID, x->{
				if(x.get("nkToken") == JSONObject.NULL || !hash.equals(x.getString("nkToken"))){
					if(!token.startsWith("hyd") && isNKToken(userID, token)){ 
						x.put("nkToken", Util.hash(token))
							.put("userID", userID);
						success[0] = true;
					}else if(isHydarToken(x, token)) {
						success[0] = true;
					}
				}else
					success[0] = true;
				return x;
			});
			if(!success[0])
				throw new NKVerifyException("Invalid token");
		}
	 	public static JSONObject getAllAchievements(Path dataPath) {
	 		getAchievements("BTD4",dataPath);
	 		return nk_ach;
	 	}
		public static JSONArray getAchievements(String game, Path dataPath){
			if(nk_ach.isEmpty()){
				synchronized(nk_ach){
					for(String g:  Profile.games){
						try{
							Path f = dataPath.resolve(g.replace(":","") +".json");
							nk_ach.put(g, new JSONArray(Files.readString(f)));
						}catch(IOException ioe){
							ioe.printStackTrace();
						}
					}
				}
			}
			return nk_ach.getJSONArray(game);
		}
		public static JSONObject getAchProgress(String game, String userID) {
			if(!Profile.games.contains(game))
				return null;
			var ret = store.get("amf", userID, "ach");
			if(ret==null)
				return new JSONObject(0);
			return ret.optJSONObject(game, new JSONObject(0));
		}
		/**allAchData needed so data can be reused*/
		public static JSONArray getMyAchievements(String game, String userID, JSONObject allAchData){
			if(!Profile.games.contains(game))
				return null;
			JSONArray j = allAchData.getJSONArray(game);
			JSONObject myAch = store.get("amf", userID, "ach");
			if(myAch!=null)myAch=myAch.optJSONObject(game);
			for(var x: Util.jIter(j)){
				int perc = myAch==null ? 0 : myAch.optInt(""+x.getInt("id"));
				x.put("perc",(double) perc)
					.put("credited",perc>100)
					.put("userid",Double.parseDouble(userID));
			}//IO.println(j);
			return j;
		}
		public static List<Object> setAchievement(String userID, String token, String game, double ach_id, double perc, Path dataPath){
			if(!Profile.games.contains(game))
				return null;
			verifyNK(userID, token);
			JSONArray j = getAchievements(game, dataPath);
			int achID = (int)ach_id;
			var ach = Util.jStream(j).filter(x->x.getInt("id") == achID).findFirst().orElse(null);
			if(ach == null)
				return null;
			List<Object> ret = new ArrayList<>();
			ret.add(achID);
			LongAdder ap = new LongAdder();
			store.update(List.of("amf", userID, "ach"),x_->{
				if(x_==null){
					x_ = new JSONObject();
				}
				if(!x_.has(game))
					Profile.addGlobalPlayer(game);
				var x = x_.optJSONObject(game, new JSONObject());	
				int oldPerc = (int) x.optDouble(""+achID,0d);
				int newPerc = Math.max(oldPerc, (int) perc);
				ret.add((double)newPerc);
				if(newPerc > 0)
					x.put(""+achID, newPerc);
				ret.add((oldPerc < 100 && newPerc >= 100) ? "u" : "n");
				if(oldPerc < 100 && newPerc >= 100){
					ap.add(ach.getInt("points"));
				}
				return x_.put(game, x);
			});
			if("u".equals(ret.get(2)))
				addGlobalAchievement(game, achID);
			if(ap.sum()>0)
				addAP(userID, (int)ap.sum());
			return ret;
		}
		private static void addAP(String userID, int ap){
			Profile.update(userID, x->x.put("ap",x.getInt("ap")+ap));
		}
		public static void addGlobalPlayer(String game) {
			if(!games.contains(game))throw new NKVerifyException("unknown game");
			store.update(List.of("amf","globalAchievements"),x->{
				if(x==null)x=new JSONObject();
				var ach = x.optJSONObject(game,new JSONObject());
				ach.put("players",ach.optInt("players")+1);
				x.put(game, ach);
				return x;
			});
		}
		private static void addGlobalAchievement(String game, int achID) {
			if(!games.contains(game))throw new NKVerifyException("unknown game");
			store.update(List.of("amf","globalAchievements"),x->{
				if(x==null)x=new JSONObject();
				var ach = x.optJSONObject(game,new JSONObject());
				ach.put(""+achID,ach.optInt(""+achID)+1);
				x.put(game, ach);
				return x;
			});
		}
		static JSONArray getDaily(String userID, String rewardID_) {
			String rewardID = switch(rewardID_) {
				case "BTD5"-> "3";
				case "BSM2" -> "4";
				default -> rewardID_;
			};
			return get(userID)
					.optJSONObject("dailies", new JSONObject(0))
					.optJSONArray(rewardID, null);
		}
		public static Map<String,?> checkDaily(String userID, String rewardID) {
			var d = getDaily(userID, rewardID);
			boolean claimed = d!=null && d.length()==2 && !isBeforeDay(d.getLong(1)*1000, true);
			if(!claimed)
				return Map.of("available",true);
			else {
				var now = LocalDateTime.ofInstant(Instant.now(), ZoneId.of("UTC")).plusDays(1);
				var tomorrow = now.toLocalDate().plusDays(1).atStartOfDay();
				var timeLeft = HHMMSS.format(LocalTime.ofSecondOfDay(Duration.between(now, tomorrow).toSeconds()));
				return Map.of("hoursToWait", timeLeft);
			}
		}
		public static boolean claimDaily(String userID, String rewardID, String token) {
			Profile.verifyNK(userID, token);
			var d = getDaily(userID, rewardID);
			boolean success = d==null || d.length()!=2 || isBeforeDay(d.getLong(1)*1000, true);
			if(success)
				addDailyStreak(userID, rewardID);
			return success;
		}
		
		static boolean isBeforeDay(long lastClaim, boolean todayOrYesterday) {
			var givenLDT = LocalDate.ofInstant(Instant.ofEpochMilli(lastClaim), ZoneId.of("UTC"));
			var target = LocalDate.ofInstant(Instant.now(), ZoneId.of("UTC"))
				.minusDays(todayOrYesterday?0:1);
			return target.isAfter(givenLDT);
		}
		public static int getDailyStreak(String userID, String rewardID) {
			var res = getDaily(userID, rewardID);
			return (res!=null && res.length()==2 
					&& !isBeforeDay(res.getLong(1)*1000, false)) ? res.getInt(0) + 1 : 1;
		}
		static void addDailyStreak(String userID, String rewardID) {
			update(userID, x->{
				var dailies = x.optJSONObject("dailies", new JSONObject());
				var daily = dailies.optJSONArray(rewardID);
				int streak = 1;
				if(daily!=null && daily.length()==2) {
					streak = isBeforeDay(daily.getLong(1) * 1000, false) ? 1 : daily.getInt(0) + 1;
				}
				return x.put("dailies", 
					dailies.put(rewardID, 
						new JSONArray(2)
							.put(streak)
							.put(System.currentTimeMillis()/1000)
						)
					);
			});
		}
}