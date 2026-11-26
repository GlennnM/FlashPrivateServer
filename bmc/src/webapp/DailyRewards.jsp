<%@page import="xyz.hydar.bmc.Profile"%>
<%@page import="org.json.JSONObject"%>
<%@page import="java.nio.charset.StandardCharsets"%>
<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
    pageEncoding="ISO-8859-1"%> 
<%@ page session='false' %>
<%@ page import="javax.sql.*,javax.naming.InitialContext,javax.servlet.http.*,javax.servlet.*"%>
<%@ include file="BMC_Data.jsp" %>
<%-- Has nothing to do with bmc(todo: move). Requires client modification - the original request is AMF.--%>
<%! 
%>
<%
if(request.getMethod().equals("POST")){   
	String userID = request.getParameter("userID");
	String token = request.getParameter("token");
	String rewardID = request.getParameter("rewardID");
	String operation =request.getParameter("operation");
	JSONObject reply = new JSONObject();
	switch(operation){
		case "check":
			reply = new JSONObject(Profile.checkDaily(userID, rewardID));
			break;
		case "claim":
			reply.put("success", Profile.claimDaily(userID, rewardID, token));
			break;
	}
	response.resetBuffer();
	response.setContentType("application/json");
	//because the function we chose to use in sas4 uses this format
	out.print(new JSONObject().put("data",reply.toString()));
	return;
}else{
	%><html><body>
	the thing you were looking for wasnt there or something
	</body></html>
	<%
}

%>
