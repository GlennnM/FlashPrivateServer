<%@page import="java.util.Objects"%>
<%@page import="org.json.JSONArray"%>
<%@page import="java.util.LinkedHashMap"%>
<%@page import="xyz.hydar.bmc.Util"%>
<%int tab = 1; boolean bigHydar = false;%>
<%@include file = "BaseMenu.jsp"%>
<style>
.selector{
	position:absolute;
	top:30%;
	left:40%;
	width:470px; 
	max-height:300px;
	/*height:300px;*/
    background : rgb(51, 57, 63);
    color:white;
	margin-left:-180px; 
	text-align: center;
	font-family:calibri, arial;
	 font-size:20px;
	margin-top:-60px;
    z-index: 30;
	display:grid;
	grid-template-columns: repeat(9,50px);
	overflow-y:auto;
	align-items: start;
	align-content: flex-start
}
#clanSelector{
	left:55%;
	 font-style: italic;
	padding-left:20px;
	overflow-y:hidden;
	width:270px; 
	grid-template-columns: repeat(5,50px);
}
#avatarSelector{
 font-style: italic;
}
#achSelector{
	grid-template-columns: repeat(2,220px);
}
.achSelectorBox{
	font-size:10px;
	 border: 2px solid black;
  border-radius: 4px;
	text-align:left;
	font-style:italic;
	height:70px;
}
.achSelectorBox img{
  border-radius: 4px;object-fit: cover;
	float:left;
	margin-right:5px;
}
.achSelectorBox b{
	font-size:14px;
	font-style:normal;
}
.apAmount{
	background:red;
	margin-top: -2px;
	height:15px;
	top:2px;
	float:right;
	right:0px;
	border-radius:4px;
	margin-left:5px;
	line-height: normal;
	padding-bottom:2px;
	position:relative;
	display:block;
	text-align:right;
	font-weight:bold;
	font-style:normal;
	vertical-align: top;
	z-index:5;
	border:0px;
	font-size:15px;
}
.apAmount img{
float:left;
margin-top:1px;
margin-right:0px;
}
.selItem{
width:40px;
height:40px;
margin:5px;
float: left;
  display: inline-block;
  background-size:cover;
}
.selItemFade{
text-align:center;
opacity:0.5;
color:white;
font-size:32px;
font-weight:bold;
vertical-align:center;
pointer-events: none;
}
.toplink{
color:skyblue;
text-decoration:underline;
position:absolute;
top:-20px;
font-size:17px;
cursor: pointer;
display:inline
}
.toplink:hover{
	font-size:19px
}
#myClan:hover{
font-size:22px;
}
#avBG {
	margin-left:1px;
	margin-top:1px;
	position: absolute;
	width: 156px;
	height: 156px;
	border-radius: 30%;
	object-fit: cover;
	z-index: 1;
	transform: scale(0.57);
}
#avCont:hover{
	margin:-2px -2px;
}
#avCont:hover #avBG{
	margin-left:2px;
	transform: scale(0.5985);
}
#myAvatar{
	width:80px;
	height:80px
}
#avCont:hover #myAvatar{
	width:84px;
	height:84px
}
.selItem:hover{
width:50px;
height:50px;
margin:0px;
}
.locked {
	left:0%;
    text-align:center;
    top: 30px;
}
#wof{
	animation: spin 0.2s infinite linear;
}
@keyframes spin {
  to {
    transform: rotate(1turn);
  }
}
</style>
<div id="avatarSelector" class="selector" hidden=1>
<a style="grid-column: 1 / -1;">Select avatar...<br></a>

</div>
<div id="clanSelector" class="selector" hidden=1>
<a style="grid-column: 1 / -1;">Select clan...<br></a>

</div>

<div id="achSelector" class="selector" hidden=1>
<%-- <a style="grid-column: 1 / -1;">Select clan...<br></a>--%>

</div>
<%!
static final int colorOffset(int lvl){
	return 
			lvl<10?0:
			lvl<20?-156:
			lvl<30?-156*2:
			lvl<40?-156*3:
			lvl<50?-156*4:-156*5;
}
static final String color(int lvl){
	return 
			lvl<10?"skyblue":
			lvl<20?"green":
			lvl<30?"yellow":
			lvl<40?"orange":
			lvl<50?"red":
			"gold";
}static final String color(String clan_or_game){
	return switch(clan_or_game){
		case "Black Cobras","Shining Blade","BTD5"->"yellow";
		case "Dark Matter"->"purple";
		case "Iron Phoenix","Tower Keepers","BSM2"->"orange";
		case "Night Jackals","Blue Wolves","Fortress: Destroyer"->"blue";
		case "Thunderbolts","Falcons"->"goldenrod";
		case "The Watchers", "BTD4"-> "white";
		case "MonkeyCity"->"lime";
		case "Battle Panic"->"lightgreen";
		case "XIII","SAS TD"->"green";
		case "White Tigers","Battles"->"cyan";
		case "Red Storm","Scorpions","SAS4"->"red";
		case "SAS3"->"salmon";
		default->"red";
	};
}
static final String image(String clan){
	var c = URLEncoder.encode(clan.replace(" ","-").toLowerCase(), UTF_8);
	return "<img width=20px height=20px alt='%s' src='https://cdn.nkstatic.com/clans/shields/%s/thumb/%s.png' />"
			.formatted(c, c, c.replace("jackals","jackal").replace("scorp","the-scorp").replace("thund","Thund").replace("xiii","XIII"));
}
%><script>function color(clan_or_game) {
    switch (clan_or_game) {
        case "Black Cobras":case "Shining Blade":case "BTD5":
            return "yellow";
        case "Dark Matter":
            return "purple";
        case "Iron Phoenix":case "Tower Keepers":case "BSM2":
            return "orange";
        case "Night Jackals":case "Blue Wolves": case "Fortress: Destroyer":
            return "blue";
        case "Thunderbolts":case "Falcons":
            return "goldenrod";
        case "The Watchers":case "BTD4":
            return "white";
        case "MonkeyCity":
        	return "lime";
        case "Battle Panic":
            return "lightgreen";
        case "XIII":case "SAS TD":
            return "green";
        case "White Tigers":case "Battles":
            return "cyan";
        case "SAS3":
        	return "salmon";
        case "Red Storm":case "Scorpions":case "SAS4":
            return "red";
        default:return "red";
    }
}</script><%
%>
<%
String searchUser = request.getParameter("viewing");
String targetUserID, targetUsername;
if(searchUser!=null && !searchUser.isEmpty()){
	if(!searchUser.equalsIgnoreCase(username))toJS.accept(searchUser,1);
	var tmpUserID = Profile.updateIndex(x->x).optString(searchUser.toLowerCase(), userID);
	if(tmpUserID == null){
		popup.accept("User not found; make sure they have hydar username");
		targetUserID = userID; 
		targetUsername = hasHydarID ? hydarUsername : username;
	}else{
		targetUserID = tmpUserID; 
		targetUsername = Objects.equals(userID,targetUserID) ? username : searchUser;
		profile = Profile.get(targetUserID);
	}
}else{
	targetUserID = userID;
	targetUsername = hasHydarID ? hydarUsername : username;
}
if(!Profile.isValid(targetUsername))targetUsername="invalid";
if((loggedIn || targetUsername != null) && profile!=null){
	
	boolean isMe = Objects.equals(userID,targetUserID);
	int ap = profile.optInt("ap");
	int level = Profile.getLevel(ap);
	String levelTitle = Profile.getLevelTitle(level);
	String clan = Profile.clans.get(profile.optInt("clan"));
	String avatar = profile.optString("avatar");
	int wofs = !isMe ? 0 : (level+1 - profile.optInt("wof",2));
	boolean hasWof = isMe && wofs > 0;
	if(avatar==null)avatar = "nk-monkey.png";
	%>
	<p class="hydarLogo" id="leftCol" style="color:rgb(255,255,255);font-family:calibri, arial; font-size:20px;margin:15px">
	<a id='avCont' href="#" onclick="selectAvatar()" style="position:relative;float:left;margin-right:10px;display: grid;place-items: center;">

		<img id="myAvatar" src="https://avatars.nkstatic.com/large/<%=avatar%>" style="border-radius: 50%;object-fit: cover;z-index: 2;position: relative;">
		<img id="avBG" style="object-position: <%=colorOffset(level)%>px;" src="https://cdn.nkstatic.com/assets/background-shadow-large-avatar-level-colours-c22aa5c3bf30a708081720854f30df86.png">
	</a>
	<b><a title="<%=levelTitle%>" style="color:<%=color(level)%>">[<%=level%>]</a> 
	<a id="myUsername" style="white-space: nowrap;display: inline-block; width: 140px;"><%=targetUsername%></a>
	<script>
		let el = $("myUsername"), size = 20;
	    while (el.scrollWidth > 140 && --size > 10)
	        el.style.fontSize = size + "px";
	</script>
	<br> 
	<%=miniHydar%>&nbsp;<%=ap%></b>
	<% if(hasWof && version!=null/*5.4+*/){%>
		<a onclick='window.nkarchive.sendUserData("open-wof")' href="#">
		<img id="wof" title="Get your level spin! (x<%=wofs%>)" src = https://hydar.xyz/images/notifhydar.png style='width:20px;height:20px;' alt='Hydar'>
		</a>
	<%} %>
	<br>
	<a onclick='selectClan()' id="myClan" href="#">
	<b style = "color:<%=color(clan) %>"><%=image(clan)%>&nbsp;<%=clan%></b>
	</a>
	<br><br>
	Games:<br>
	
	</p>
	<script type="text/javascript">
	const avatars = <%= new JSONArray(Profile.avatarURLs) %>;
	const clans = <%=new JSONArray(Profile.uniqueClans) %>
	let loaded = {"avatar":false,"clan":false};
	function selectThing(thing){
		let sel = $(thing==="avatar" ? "avatarSelector" : "clanSelector");
		sel.hidden=null;
		$("overlay").hidden=null;
		if(!loaded[thing]){
			for(let ava of (thing=="avatar" ? avatars : clans)){
				//let img = document.createElement("img");
				//img.setAttribute("src",);
				let link = document.createElement("a");
				link.href="#";
				link.classList.add("selItem");
				let clan1 = encodeURIComponent(ava.replace(" ","-").toLowerCase());
				link.style.backgroundImage = 
					thing=="avatar"?
					`url('https://avatars.nkstatic.com/small/${ava}')`:
					`url('https://cdn.nkstatic.com/clans/shields/${clan1}/thumb/${clan1.replace("jackals","jackal").replace("scorp","the-scorp").replace("thund","Thund").replace("xiii","XIII")}.png')`
				;
					
				
				sel.appendChild(link);
				let req = thing!="avatar" ? -1 : ava.includes("-") ? parseInt(ava.split("-")[0]) : -1;
				if(req > <%=level%>){
					link.classList.add("selItemFade");
					let div = document.createElement("div");
					div.classList.add("locked");
					div.innerText=req;
					link.appendChild(div);
				}else
					link.onclick = ()=>redirParam(thing=="avatar" ? "newAvatar" : "newClan",ava);
			}
		}
		loaded[thing]=true;
	}
	async function selectAch(game){
		let sel = $("achSelector");
		sel.hidden=null;
		$("overlay").hidden=null;
		[...sel.children].forEach(x=>sel.removeChild(x));
		let progress = achProgress[game];
		let r = await fetch(`/amf_data/ach/${encodeURIComponent(game.replace(":",""))}.json`);
		let achs = JSON.parse(await r.text());
		for(let ach of achs){
			if(progress[ach.id]>=100){
				let div = document.createElement("div");

				let ap = document.createElement("div");
				ap.className="apAmount";
				ap.innerHTML="<%=miniHydar2%>"+ach.points;
				div.appendChild(ap);
				
				div.className="achSelectorBox";
				let img = document.createElement("img");
				div.appendChild(img);

				img.src = ach.thumb;

				div.innerHTML+=`<b>${ach.ach_name}</b><br>${ach.description}`;
				sel.appendChild(div);
			}
		}
	}
	function selectAvatar(){
		if(<%=isMe%>)selectThing("avatar");
	}
	function selectClan(){
		if(<%=isMe%>)selectThing("clan");
	}
	if(!<%=isMe%>){
		$("avCont").style.pointerEvents="none";
		$("myClan").style.pointerEvents="none";
	}
	</script>
	<script>
	let achProgress = <%=
		new JSONObject(Profile.games.stream().collect(
				Collectors.toMap(x->x, x->Profile.getAchProgress(x, targetUserID)/*, (x,y)->x, ()->new LinkedHashMap<>()*/)
			)
		)
	%>;
	const gamesInOrder = ["BTD4","BTD5","Battles","BSM2","MonkeyCity","SAS3","SAS TD","SAS4","Battle Blocks Defense","Battle Panic","Fortress: Destroyer","Tower Keepers"];
	async function loadAch(){
		let divs = {};
		for(let game of gamesInOrder){
			let div = document.createElement("a");
			div.innerHTML=`<i style="color:gray;font-size:15px">${game}: loading...</i><br>`;
			$("leftCol").appendChild(div);
			divs[game]=div;
		}
		for(let game of gamesInOrder/*Object.keys(achProgress).sort()*//*.map(x=>Object.values(achProgress[x]).sum())*/){
			(async ()=>{
				try{
					let progress = achProgress[game];
					let r = await fetch(`/amf_data/ach/${encodeURIComponent(game.replace(":",""))}.json`);
					let achs = JSON.parse(await r.text());
					let totalAP=0, totalA=0, myAP=0, myA = 0;
					//console.log(achs);
					for(let ach of achs){
						//out.print(ach);
						if(ach.id == 457)continue;
						totalA+=1;
						totalAP+=ach.points; 
						if(progress[ach.id]>=100){
							myA+=1;
							myAP+=ach.points;
						}
					}
					
					if(myA==0){
						divs[game].innerHTML = `<i style="color:gray;font-size:15px">${game}: (no achievements)*</i><br>`;
					}else{
						divs[game].innerHTML = `<a href="#" onclick="selectAch('${game}');" style="color:${color(game)};font-size:15px"> ${game.replace(": Destroyer","")}:</a> 
							<a href="#" onclick="selectAch('${game}');" style="color:${myA == totalA?"cyan":"white"};font-size:15px">
							${myA}/${totalA}, ${myAP}/${totalAP} <%=miniHydar2%></a> <br>`;
					}
				}catch(e){
					divs[game].innerHTML = `<i style="color:gray;font-size:15px">${game}: (error)</i><br>`;
				}
			})();
		}
	}
	loadAch();
	function copyURL(){
		
		let url = new URL(window.location.href);
        url.search = "";
        url.pathname = "/profile/<%=targetUsername%>";
        try{
        	navigator.clipboard.writeText(url.href);
        }catch(e){
			popup("Clipboard didn't work");
        }
	}
	</script>
	
	
	
	<div style = "color:rgb(255,255,255); font-family:calibri, arial; font-size:18px; z-index:1; position:absolute; text-align:left; left:50%; display:block; top:40px;">
		<form method="post" action=""  >
		<%
		if(!targetUserID.equals(userID)){
			%>
				<div class='toplink' onclick = 'redirParam("viewing",null)'>
				&lt;&lt;Back to your profile...
				</div>
			<%
		}
		
		%>
		<div class='toplink' style='right:-40px' onclick = 'copyURL()'>
		(Copy URL)
		</div>
		Add friend:
		<br>
		<input id="friend" type="text" name="friend" size = "20px" style="" placeholder = "Username">
		 
		<input type="submit" name="submit" value = "Go" class= "button3" style="top:0px"><br>
		<input type="hidden" name="op" value = "friend">
		</form>
		
		<form method="post" action=""  >
		View profile:
		<br>
		<input id="targetUsername" type="text" name="viewing" size = "20px" style="" placeholder = "Username">
		<input type="submit" name="submit" value = "Go" class= "button3" style="top:0px"><br>
		</form>
		<br> 
		<%var empty = new JSONArray(); 
		Consumer<JSONArray> printFriends = friends->{
			for(String s: Util.jIterS(friends)){
				var fp = Profile.get(s);
				var fa = fp.optString("avatar","nk_monkey.png");
				var fn = fp.optString("hydarUsername");
				if(fn.isEmpty()) fn = fp.optString("username");
				%><a title='<%=fn%>' href='#' onclick='redirParam("viewing","<%=fn%>")'>
				<img src = 'https://avatars.nkstatic.com/small/<%=fa%>' class='inline20'/>
				</a> <%
			}
		};
		
		%>
		Friends:
		<%printFriends.accept(profile.optJSONArray("friends", empty));%>
		<br>
		Following:
		<%printFriends.accept(profile.optJSONArray("following", empty));%>
		<br>
		Followers:
		<%printFriends.accept(profile.optJSONArray("followers", empty));%>
		<br>
	</div>
<%}else{ %>
	<b style = "color:rgb(255,255,255); font-family:calibri, arial; font-size:20px;">Not logged in...</b>
<%}%>
<%
		try{
			if(request.getMethod().equals("POST")){
				String op = request.getParameter("op");
				if(op!=null)
					switch(op){
					case "friend":
						toJS.accept(request.getParameter("friend"),1);
						boolean success = Profile.addFriend(userID, token, request.getParameter("friend"));
						if(success){
							%> <script>window.location="";</script><%
						}else{
							throw new NKVerifyException("Already following or friends");
						}
						break;
					}
			}else if(request.getParameter("newAvatar")!=null){
				Profile.changeAvatar(userID, token, request.getParameter("newAvatar"));
				%> <script>redirParam("newAvatar" ,null);</script><%
			}else if(request.getParameter("newClan")!=null){
				Profile.changeClan(userID, token, Profile.clans.indexOf(request.getParameter("newClan")));
				%> <script>redirParam("newClan" ,null);</script><%
			}
		}catch(Exception e){
			e.printStackTrace();
			popup.accept(e instanceof NKVerifyException ? 
					e.getMessage().replaceAll("[^\\w -,]", "").toLowerCase() :
					e.getClass());
		}

%>
	<script>
	if(window["jsp1"])
		$("friend").value=jsp1;
	</script>	
<%		
%>
<p id="notices" onclick = "$('notices').innerText='';" style = "color:rgb(255,255,255); font-family:calibri, arial;font-size:12px; position:fixed; position:absolute; text-align:left; left:50%; display:block; bottom:0px;">
* "No achievements" may display if a game hasn't been synced to <%=aHydar(15) %> yet.
To sync a game to <%=aHydar(15) %>, just play it while logged in to NK! <br><br>
Fortress: Destroyer and Tower Keepers are not currently saveable, but <%=aHydar(15) %> will import their achievements if you open BMC.
</p>
</body>
</html>