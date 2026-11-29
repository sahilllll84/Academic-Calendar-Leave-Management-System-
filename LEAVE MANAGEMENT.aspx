<%@ Page Language="C#" AutoEventWireup="true" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Academic Calendar & Leave Application</title>
    
    <!-- Simplified, Basic CSS -->
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #ffffff;
            color: #333333;
            margin: 20px;
        }

        .container {
            width: 450px;
            margin: 0 auto;
            padding: 20px;
            border: 1px solid #ccc;
        }

        h2 {
            margin-top: 0;
            font-size: 18px;
            border-bottom: 1px solid #ccc;
            padding-bottom: 8px;
        }

        .form-table {
            width: 100%;
        }

        .form-table td {
            padding: 6px 0;
            font-size: 14px;
            vertical-align: top;
        }

        .form-table td:first-child {
            width: 35%;
        }

        .input-control {
            width: 100%;
            padding: 4px;
            box-sizing: border-box;
        }

        .btn-submit {
            padding: 6px 14px;
            cursor: pointer;
        }

        .calendar-style {
            width: 100% !important;
            border: 1px solid #ccc !important;
        }

        .success-box {
            margin-top: 15px;
            padding: 10px;
            border: 1px solid #ccc;
            background-color: #f9f9f9;
            font-size: 14px;
        }
    </style>

    <!-- C# Server Code -->
    <script runat="server">
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Retrieve saved name from Cookie if it exists
                HttpCookie empCookie = Request.Cookies["EmpNameCookie"];
                if (empCookie != null)
                {
                    txtEmployeeName.Text = empCookie.Value;
                    chkRemember.Checked = true;
                }
            }
        }

        protected void calLeaveDate_SelectionChanged(object sender, EventArgs e)
        {
            // Format selected date as dd-MM-yyyy
            lblSelectedDate.Text = "Selected Date: " + calLeaveDate.SelectedDate.ToString("dd-MM-yyyy");
            lblSelectedDate.ForeColor = System.Drawing.Color.Green;
        }

        protected void btnApplyLeave_Click(object sender, EventArgs e)
        {
            if (calLeaveDate.SelectedDate != DateTime.MinValue)
            {
                // Pass date in dd-MM-yyyy format to Leave Form view
                lblLeaveDate.Text = calLeaveDate.SelectedDate.ToString("dd-MM-yyyy");
                pnlCalendar.Visible = false;
                pnlForm.Visible = true;
            }
            else
            {
                lblSelectedDate.ForeColor = System.Drawing.Color.Red;
                lblSelectedDate.Text = "Please select a date from the calendar first.";
            }
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            // Basic Validation
            if (string.IsNullOrWhiteSpace(txtEmployeeName.Text))
            {
                pnlSummary.Visible = true;
                lblMessage.ForeColor = System.Drawing.Color.Red;
                lblMessage.Text = "Please enter Employee Name.";
                return;
            }

            if (ddlLeaveType.SelectedValue == "")
            {
                pnlSummary.Visible = true;
                lblMessage.ForeColor = System.Drawing.Color.Red;
                lblMessage.Text = "Please select a Leave Type.";
                return;
            }

            // Save / Clear Cookie Logic
            if (chkRemember.Checked)
            {
                HttpCookie cookie = new HttpCookie("EmpNameCookie", txtEmployeeName.Text);
                cookie.Expires = DateTime.Now.AddDays(30);
                Response.Cookies.Add(cookie);
            }
            else
            {
                if (Request.Cookies["EmpNameCookie"] != null)
                {
                    HttpCookie cookie = new HttpCookie("EmpNameCookie");
                    cookie.Expires = DateTime.Now.AddDays(-1);
                    Response.Cookies.Add(cookie);
                }
            }

            // Display submission confirmation
            pnlSummary.Visible = true;
            lblMessage.ForeColor = System.Drawing.Color.Green;
            
            lblMessage.Text = $"<b>Leave Application Submitted Successfully for {txtEmployeeName.Text} on {lblLeaveDate.Text}!</b>" +
                              $"<br/><br/>" +
                              $"<b>Leave Type:</b> {ddlLeaveType.SelectedValue}<br/>" +
                              $"<b>Reason:</b> {(string.IsNullOrWhiteSpace(txtReason.Text) ? "N/A" : txtReason.Text)}<br/>" +
                              $"<b>Remember Name:</b> {(chkRemember.Checked ? "Checked" : "Unchecked")}";
        }
    </script>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            
            <!-- VIEW 1: ACADEMIC CALENDAR -->
            <asp:Panel ID="pnlCalendar" runat="server">
                <h2>Academic Calendar</h2>
                
                <asp:Calendar ID="calLeaveDate" runat="server" CssClass="calendar-style" 
                    OnSelectionChanged="calLeaveDate_SelectionChanged">
                </asp:Calendar>
                
                <br />
                <asp:Label ID="lblSelectedDate" runat="server"></asp:Label>
                <br /><br />
                <asp:Button ID="btnApplyLeave" runat="server" Text="Apply Leave" CssClass="btn-submit" OnClick="btnApplyLeave_Click" />
            </asp:Panel>

            <!-- VIEW 2: LEAVE APPLICATION FORM -->
            <asp:Panel ID="pnlForm" runat="server" Visible="false">
                <h2>Leave Application Form</h2>
                <table class="form-table">
                    <tr>
                        <td>Employee Name:</td>
                        <td>
                            <asp:TextBox ID="txtEmployeeName" runat="server" CssClass="input-control"></asp:TextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>Leave Date:</td>
                        <td>
                            <asp:Label ID="lblLeaveDate" runat="server" Font-Bold="true"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td>Leave Type:</td>
                        <td>
                            <asp:DropDownList ID="ddlLeaveType" runat="server" CssClass="input-control">
                                <asp:ListItem Value="">Select Leave Type</asp:ListItem>
                                <asp:ListItem Value="Casual Leave">Casual Leave</asp:ListItem>
                                <asp:ListItem Value="Sick Leave">Sick Leave</asp:ListItem>
                                <asp:ListItem Value="Earned Leave">Earned Leave</asp:ListItem>
                            </asp:DropDownList>
                        </td>
                    </tr>
                    <tr>
                        <td>Reason:</td>
                        <td>
                            <asp:TextBox ID="txtReason" runat="server" TextMode="MultiLine" Rows="4" CssClass="input-control"></asp:TextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>Remember Name:</td>
                        <td>
                            <asp:CheckBox ID="chkRemember" runat="server" Text=" Remember my name" />
                        </td>
                    </tr>
                    <tr>
                        <td></td>
                        <td>
                            <br />
                            <asp:Button ID="btnSubmit" runat="server" Text="Submit Leave" CssClass="btn-submit" OnClick="btnSubmit_Click" />
                        </td>
                    </tr>
                </table>
                
                <!-- SUMMARY / CONFIRMATION DISPLAY -->
                <asp:Panel ID="pnlSummary" runat="server" Visible="false" CssClass="success-box">
                    <asp:Label ID="lblMessage" runat="server"></asp:Label>
                </asp:Panel>
            </asp:Panel>

        </div>
    </form>
</body>
</html>