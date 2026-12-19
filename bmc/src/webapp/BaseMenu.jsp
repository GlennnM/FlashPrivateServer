
<%@page import="java.net.URLEncoder"%>
<%@page import="java.util.Base64"%>
<%@page import="java.util.function.BiConsumer"%>
<%@page import="java.util.function.Consumer"%>
<%@page import="xyz.hydar.bmc.AMFService.NKVerifyException"%>
<%@page import="org.json.JSONObject"%>
<%@page import="java.io.IOException"%>
<%@page import="java.nio.file.Path"%>
<%@page import = "static java.nio.charset.StandardCharsets.UTF_8" %>
<%@page import="java.util.List"%>
<%@page import="xyz.hydar.bmc.FileObjectStore"%>
<%@page import="java.util.stream.Collectors"%>
<%@page import="xyz.hydar.bmc.Profile"%>	
<%@page import="java.time.Instant"%>
<%@page import="java.nio.file.attribute.FileTime"%>
<%!
static volatile FileObjectStore store;
static final String aHydar(int size){
	return "<img src = https://hydar.xyz/images/notifhydar.png style='width:%dpx;height:%dpx;' alt='Hydar'>".formatted(size,size);
	
}
static final String miniHydar = aHydar(20);
static final String miniHydar2 = aHydar(15);
static final boolean bigHydar = true;
static final int tab=0;
%>

<%
BiConsumer<String,Integer> toJS = (x, v)->{
	if(v<0)v=0;
	if(x==null)return;
	%><script>
	window["jsp<%=v%>"] = decodeURIComponent("<%=URLEncoder.encode(x, UTF_8)%>").replace(/\+/g, " ");
	</script>
	<%
};
Consumer<Object> popup = (msg)->{
	%><script>
	document.addEventListener("DOMContentLoaded",()=>{
		document.getElementById("popup").hidden = null;
		//document.getElementById("overlay").hidden = null;
		document.getElementById("popup").innerText += ("<%= msg %>");
		setTimeout(hidePopups, 10000);
	});
	</script><%
};
//--> web with nodejs in?? params that are obtained through node????
//--> in-client webpage that sends api calls --> more secure
//-->-->counterpoint: nk uses webpage

// basically all the info we need is in the client anyways?
// -->-->problem: need to work with renderer.js which is annoying
//shows nk account using nk cookie stuff
//shows some kind of save status
//option to log in as a hydar account
//
// start with login.jsp probably
// URL params: nk username if present, 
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
boolean isNKA = "flashArchive".equals(request.getHeader("user-agent"));
String logout = request.getParameter("logout");
if(logout!=null){
	session.removeAttribute("username");
	session.removeAttribute("userID");
	session.removeAttribute("token");
	response.sendRedirect(isNKA ? "https://ninjakiwi.com/flash/logout" : response.encodeURL(request.getRequestURI()));
	return;
}
String qUsername = request.getParameter("username");
String qUserID = request.getParameter("userID");
String qToken = request.getParameter("token");
String qSaveMode = request.getParameter("saveMode");
String qVersion = request.getParameter("version");
if(qVersion!=null)
	session.setAttribute("version", qVersion);
if(qUserID!=null){
	try{
		Profile.verifyNK(qUserID, qToken);
		session.setAttribute("username", qUsername);
		session.setAttribute("userID", qUserID);
		session.setAttribute("token", qToken);
		if(qSaveMode!=null)
			session.setAttribute("saveMode", qSaveMode);
		response.sendRedirect(response.encodeURL(request.getRequestURI()));
		return;
	}catch(Exception e){
		e.printStackTrace();
		popup.accept(e instanceof NKVerifyException? "Invalid token found!! Try logging in again." : e.getClass());
	}
}
String username = (String)session.getAttribute("username");
String userID = (String)session.getAttribute("userID");
String token = (String)session.getAttribute("token");
String saveMode = (String)session.getAttribute("saveMode");
String version = (String)session.getAttribute("version");
boolean noHydar = "NK_ONLY".equals(saveMode) || "NONE".equals(saveMode);
boolean noNK = "HYDAR_ONLY".equals(saveMode) || "NONE".equals(saveMode);
boolean loggedIn = userID != null;
if(loggedIn){
	try{
		Profile.verifyNK(userID, token);
	}catch(Exception e){
		e.printStackTrace();
		popup.accept(e instanceof NKVerifyException? "Invalid token found!! Try logging in again." : e.getClass());
	}
}
if(!Profile.isValid(username))username="invalid";
var profile = loggedIn ? Profile.get(userID) : null;
boolean isHydarLogin = loggedIn && token.startsWith("hyd");
boolean hasHydarID = loggedIn && profile.get("hydarUserID") != JSONObject.NULL;
String hydarUsername = hasHydarID ? profile.getString("hydarUsername") : null;
boolean hasNKID = loggedIn && profile.get("userID") != JSONObject.NULL;



// display NK status
// display which games are active using hydar server
// display hydar status
// state 1: no nk, no hydar -> show hydar login and register
// state 2: nk, no hydar -> show nk logged in, show hydar linking oiption
// state 3: nk, hydar linked, logged in NK -> mention hydar linking w/o prompt
// state 4: nk, hydar linked, logged in hydar -> show nk not logged in, hydar status, "a linked acc exist"
// state 5: hydar-only account logged in -> same as 4 but wi
//for friends support, need to create username->uid linkage in Profile.update, reconcile with registration
//client side cookie spec on how it will know how logged in?
//-->needs to be persistent
//-->if token starts in "hyd", function in hydar-only mode
//-->this now tells us how logged in here as well
//--> state 1: userid is null
//--> state 2: not null, not hydr, verifies, profile.hydarUserID null
//--> state 3: not null, not hydr, verifies, profile.hydarUserID not null
//--> state 4: not null, hydr, verifies, profile.nkUserID not null
//--> state 5: not null, hydr, verifies, profile.nkUserID null
//POST operations:
//--> log in to hydar
//--> register a hydar
//--> log out of hydar(client only?)
//--> add hydar login to nk
//--> change username(3,4,5)
//--> change password(3,4,5)
//--> change clan/avatar, add friends... (5.1 or smth probably)
//TODO: smtp for reset
//TODO: no double refresh
//placeholder stuff from index.jsp
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="ISO-8859-1">
<title>Flash Private Server</title>
<link rel="icon" href="/favicon.ico"/>
<link rel="shorcut icon" href="/favicon.ico"/>



<style>
			.inline20{
			vertical-align: middle;
			height:20px;
			width:20px;
			border-radius: 50%;
  			object-fit: cover;
			}
			.header{
				color:gray; 
				font-size:18px; 
				font-family:calibri, arial; 
				text-align:center;
				position:relative;
				font-weight:bold;
				font-style:italic;
                white-space: nowrap;
				text-decoration: none;
				left:0px;top:-3px;
				display:grid;
				grid-template-columns: 1fr 10px 1fr 10px 1.5fr 10px 1.2fr 10px 1fr;
			}
			a{
				text-decoration: none;
				color:inherit
			}
			a:hover{
				font-size:20px;
			}
			#overlay{
			    position   : absolute;
			    top        : 0;
			    left       : 0;
			    width      : 100%;
			    height     : 100%;
			    background : #000;
			    opacity    : 0.5;
			    filter     : alpha(opacity=60);
			    z-index    : 5
			}
			.popup{
				position:absolute;
				top:19%;
				left:50%;
				width:450px;  
			    background : salmon;
			    opacity    : 0.9;
				margin-left:-180px; 
				text-align: center;
				 font-style: italic;
				font-family:calibri, arial;
				 font-size:20px;
				margin-top:-60px;
			    z-index    : 10
			}
[hidden] {
    display: none !important;
}
</style>
			
<script>
function hidePopups(){
	$("overlay").hidden=true;
	[...document.getElementsByClassName("selector")].forEach(x=>x.hidden=true);
	[...document.getElementsByClassName("popup")].forEach(x=>x.hidden=true);
}
function redirParam(x,v,x2=null,v2=null) {
    var searchParams = new URLSearchParams(window.location.search);
    if(x=="viewing" && !x2 && window.location.pathname.startsWith("/profile/")){
    	window.location.pathname = "/profile" + (v?("/"+v):"");
    	return;
    } else v ? searchParams.set(x,v) : searchParams.delete(x);
    	
    v2 ? searchParams.set(x2,v2) : searchParams.delete(x2);
    window.location.search = searchParams.toString();
}
</script>
</head>
<style> 
	body{
		-webkit-app-region: no-drag;
		background-image:url('https://hydar.xyz/images/hydarface.png');
		background-repeat:no-repeat;
		background-attachment:fixed;
		background-size:100% 150%;
		background-color:rgb(51, 57, 63);
		background-position: 0% 50%;
	}
</style>
<style>
.images {
	height: 140%;
	width: calc(100% + 20px);
	position: absolute;
	overflow: hidden;
	top: -40%;
	left: -20px;
	opacity: 40%;
}

.textbox {
	position: absolute;
	top: 50%;
	left: 50%;
}

.textboxmove {
	background: rgb(51, 57, 63);
	width: 550px;
	height: 480px;
	display: block;
	position: absolute;
	top: -210px;
	left: -235px;
	box-shadow: 0 0 10px rgba(0, 0, 0, 20);
}

.hydarlogo {
	position: absolute;
	top: calc(50% - 160px);
	left: calc(50% - 220px);
	opacity: 100%;
}

.button3 {
	display: inline-block;
	background-color: rgb(41, 47, 53);
	color: white;
	border: none;
	padding: 8px 12px;
	position: relative;
	left: 0px;
	top: 4px;
	border-radius: 8px;
}

.button3:hover {
	background-color: rgb(61, 97, 183);
	cursor: pointer;
}

input {
	background-color: rgb(71, 77, 83);
	color: white;
	border: none;
	padding: 8px 10px;
	border-radius: 8px;
	position:relative;
}

input:-webkit-autofill {
	-webkit-box-shadow: 0 0 0 50px rgb(71, 77, 83) inset;
	-webkit-text-fill-color: White;
}

input:-webkit-autofill:focus {
	-webkit-box-shadow: 0 0 0 50px rgb(71, 77, 83) inset;
	-webkit-text-fill-color: White;
}
</style>
<body>
<div id="overlay" hidden=1 onclick= 'hidePopups()'></div>

<div id="popup" class="popup" hidden=1>
	
</div>
<div class = "textbox"><div class = "textboxmove">
<div class = "header" id="header">
<a href="/Menu.jsp" <%if(tab==0){ %>style='color:white'<%} %>><%=miniHydar %>&nbsp; <%= loggedIn ? "status" : "login" %></a> 
/
<a href="/Profile.jsp" <%if(tab==1){ %>style='color:white'<%} %>><%=miniHydar %>&nbsp; profile</a> 
/
<a href="/Menu.jsp" <%if(tab==2){ %>style='color:white'<%} %>><%=miniHydar %>&nbsp; <s>leaderboard</s></a>
/
 <a href="/Settings.jsp" <%if(tab==3){ %>style='color:white'<%} %>><%=miniHydar %>&nbsp; settings</a>
/
  <a href="/About.jsp" <%if(tab==4){ %>style='color:white'<%} %>><%=miniHydar %>&nbsp; about</a>
</div>
<script>
function $(x){
	return document.getElementById(x);
}
[...document.getElementById("header").children].forEach(x=>x.href+=window.location.search);
</script>

<div class = "hydarlogo" style = "color:rgb(255,255,255);font-family:calibri, arial;text-align:left;font-size:12px;left:0px">
<%if(bigHydar){ %>
<img src="https://hydar.xyz/images/hydar.png" alt="hydar" style="position:absolute;left:20px;top:-50px">
<br>
<p style = "position:absolute;left:20px;top:250px;right:200px;width:250px">
<%if(loggedIn){ %> 
<a href="?logout=1" style="font-size:24px;color:blue;text-decoration: underline;">Log out...</a><br>
	 Games synced:&nbsp;<%= Profile.games.stream().filter(x->Profile.getAchProgress(x, userID).length()>0).collect(Collectors.joining(", "))%><br><%
	%> Not synced/never played/no data:&nbsp;<%= Profile.games.stream().filter(x->Profile.getAchProgress(x, userID).length()==0).collect(Collectors.joining(", "))%><br>

<%}else{%>
*A new <%=miniHydar%> account will not be able to use saves from NK servers!!!
This option is only recommended if NK's save servers do not work.<br><br>
If you log in with NK (via main Archive menu), saves will go to both servers, and you can add a <%=miniHydar%> login to that linked account from here.
<%} %>
</p>
<%} %>
</div>
