
<%@page import="xyz.hydar.bmc.Wof"%>
<%@page import="xyz.hydar.bmc.Util"%>
<%@page import="org.json.JSONArray"%>
<%@page import="org.json.JSONObject"%>
<%@page import="java.io.IOException"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.util.List"%>
<%@page import="xyz.hydar.bmc.FileObjectStore"%>
<%@page import="xyz.hydar.bmc.Profile"%>	
<%!
static volatile FileObjectStore store;
static volatile List<String> keys;
static final JSONObject SAM = new JSONObject(3).put("user_id",1).put("clan","kong").put("username","sam ninjakiwi");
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
//String user = request.getParameter("user");
//var profile = Profile.get(user);
response.setContentType("application/json");
response.resetBuffer();
out.print(
Wof.getWheel("24095321").toString());%>