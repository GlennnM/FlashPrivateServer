<%int tab = 0; %>
<%@include file = "BaseMenu.jsp"%>
<p style = "color:rgb(255,255,255); font-family:calibri, arial; font-size:20px; z-index:1; position:absolute; text-align:left; left:50%; display:block; top:calc(50% - 220px);">

<b>
Flash Private Server</b><br><br>
<b style='color:red'>NK</b>:&nbsp;<%= loggedIn ? (hasNKID ? (isHydarLogin ? 
			"Linked, but "+miniHydar+" in use instead"+"<br><i style='font-size:9pt'>("+miniHydar+" doesn't store your NK token or password, so<br> NK saves won't be attempted with only a "+miniHydar+" login.)</i>" 
			: username) 
		: "N/A ("+miniHydar+"-only account)") : "Not logged in" %>
<br>	
<%=miniHydar%>:&nbsp;<%= loggedIn ? (hasHydarID ? hydarUsername : "Linked with NK, no username yet!! Add one now!!!!") : "Not logged in" %>
<br>
<%-- Saving to&nbsp;<%=loggedIn ? ((isHydarLogin || noNK) ? 
		(noHydar ? "none": (miniHydar + " only"))  :
		noHydar ? 
		(noNK ? "NK only" : "none")
	: "both") : "none" .--%>
Saving to&nbsp;<%=(loggedIn ? ((isHydarLogin ? miniHydar + " only" : "both")+ (noHydar || noNK ? "*" : "")) : "none")  %>.
	
<%if(loggedIn){
	if(noHydar){ %>
	<br>*A communication failure occurred, disabling <%=noNK ? "all": miniHydar%> saves. 
	Restart the Archive to try resyncing from this source.
	<%}else if(noNK){ %>
	<br>*A communication failure occurred, disabling NK saves. 
	Restart the Archive to try resyncing from this source, or log in with Hydar instead.
	<%}
}%>
<br>

<%

%>
<%if(!loggedIn){ %>
<br>
<form method="post" action=""  >
<p style = "height:0; color:rgb(255,255,255); font-family:calibri, arial; z-index:1; position:fixed; position:absolute; text-align:left; left:50%; display:block; top:calc(50% - 70px);">

<%=miniHydar%> login (NOT NK LOGIN)<br>	
<input id="loginU" type="text" name="loginU" size = "20px" style="" placeholder = "Username" autofocus><br>
 

<input type="password" name="loginP" size = "20px" style="top:4px;" placeholder = "Password">
<input type="submit" name="submit" value = "Go" class= "button3">
<input type="text" hidden=1 name="op" value = "login">
<br><br> 
</form>
<br>
<br>
<form method="post" action=""  >
<p style = "height:0; color:rgb(255,255,255); font-family:calibri, arial; z-index:1; position:fixed; position:absolute; text-align:left; left:50%; display:block; top:calc(50% + 20px);">

-or-
<br>
Register new <%=miniHydar%> account*:
<br>
<input  id="loginU2" type="text" name="loginU" size = "20px" style="" placeholder = "Username"><br>
 
<input  id="email" type="text" name="email" size = "20px" style="top:4px;" placeholder = "Email (recovery only)"><br>

<input type="password" name="loginP" size = "20px" style="top:8px;" placeholder = "Password"><br> 
<input type="password" name="loginP2" size = "20px" style="top:12px;" placeholder = "Confirm password">
<input type="submit" name="submit" value = "Go" class= "button3" style="top:12px"><br><br>

<input type="hidden" name="op" value = "register">
</form>
<%}else if(!hasHydarID){ %>
<form method="post" action=""  >
<p style = "height:0; color:rgb(255,255,255); font-family:calibri, arial; z-index:1; position:fixed; position:absolute; text-align:left; left:50%; display:block;top:calc(50% + 30px);">

<br>
Add <%=miniHydar%> credentials to your NK save:
<br>
<input id="loginU" type="text" name="loginU" size = "20px" style="" placeholder = "Username" value='DO THIS NOW!!!' autofocus><br>
 
<input id="email" type="text" name="email" autocomplete="email" size = "20px" style="top:4px;" value='DO NOT LOG OUT YET!!!' placeholder = "Email (recovery only)"><br>

<input type="password" name="loginP" size = "20px" style="top:8px;" placeholder = "Password"><br>
<input type="password" name="loginP2" size = "20px" style="top:12px;" placeholder = "Confirm password">

<input type="submit" name="submit" value = "Go" class= "button3" style="top:12px"><br><br>
<input type="hidden" name="op" value = "link">
</form>

</div></div>
<%}%>

</body>
<%
if(request.getMethod().equals("POST")){
	String op = request.getParameter("op");
	try{
	switch(op){
	
		case "login":
			toJS.accept(request.getParameter("loginU"), 1);
			toJS.accept(version, 5);
			var login = Profile.login(request.getParameter("loginU"), request.getParameter("loginP"));
			%>
			<script>
			let login = <%=login%>;
			let version = window.jsp5;
			window.nkarchive?.sendUserData(login);
			if(!window.nkarchive && <%=isNKA%>)
			{
				document.getElementById("popup").hidden = null;
				//document.getElementById("overlay").hidden = null;
				document.getElementById("popup").innerText += ("Warning: window.nkarchive not found");
				setTimeout(hidePopups, 10000);
			}
			login.userID = login.id;
			let usp = new URLSearchParams(login);
			if(version)usp.set("version",version);
			window.location.search = usp.toString();
			</script>
			<%
			//window.nkarchive.sendUserData(flashvars);
			break;
		case "register":
			toJS.accept(request.getParameter("loginU"), 3);
			toJS.accept(request.getParameter("email"), 4);
			toJS.accept(version, 5);
			var reg = Profile.registerNew(request.getParameter("loginU"), request.getParameter("email"),request.getParameter("loginP"), request.getParameter("loginP2"));

			%>
			<script>
			let login = <%=reg%>;
			let version = window.jsp5;
			window.nkarchive?.sendUserData(login);
			if(!window.nkarchive && <%=isNKA%>)
			{
				document.getElementById("popup").hidden = null;
				//document.getElementById("overlay").hidden = null;
				document.getElementById("popup").innerText += ("Warning: window.nkarchive not found");
				setTimeout(hidePopups, 10000);
			}
			login.userID = login.id;
			let usp = new URLSearchParams(login);
			if(version)usp.set("version",version);
			window.location.search = usp.toString();
			</script>
			<%
			break;  
		case "link":
			toJS.accept(request.getParameter("loginU"), 1);
			toJS.accept(request.getParameter("email"), 2);
			var link = Profile.linkNewNK(request.getParameter("loginU"), request.getParameter("email"), request.getParameter("loginP"), request.getParameter("loginP2"), userID, token);

			%>
			<script>
			let usp = new URLSearchParams(window.location.search);
			usp.set("op","");
			window.location.search = usp.toString();
			</script>
			<%
			break;
		}
	}catch(Exception e){
		popup.accept(e instanceof NKVerifyException ? 
				e.getMessage().replaceAll("[^\\w -,]", "").toLowerCase() :
				e.getClass());
		%>
			<script>
			if(window["jsp1"])
				$("loginU").value=jsp1;
			if(window["jsp2"])
				$("email").value=jsp2;
			if(window["jsp3"])
				$("loginU2").value=jsp3;
			if(window["jsp4"])
				$("email").value=jsp4;
			</script>	
		<%		
	}
}

%>
</html>