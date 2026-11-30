#include <IT/globals.lsl>
key primary = NULL_KEY;
list owners = [];
integer publicaccess = FALSE;
integer groupaccess = FALSE;
key global;
key personal;
string lastglobal = "";
string name;

default
{
    state_entry()
    {
        name = llGetDisplayName(llGetOwner());
        llListen(MANTRA_CHANNEL, "", NULL_KEY, "");
    }

    link_message(integer sender_num, integer num, string str, key id)
    {
        if(num == S_API_STARTED)
        {
            llSetTimerEvent(10.0);
        }
        else if(num == S_API_OWNERS)
        {
            owners = [];
            list new = llParseString2List(str, [","], []);
            integer n = llGetListLength(new);
            while(~--n)
            {
                owners += [(key)llList2String(new, n)];
            }
            primary = id;
        }
        else if(num == S_API_OTHER_ACCESS)
        {
            publicaccess = (integer)str;
            groupaccess = (integer)((string)id);
        }
    }

    attach(key id)
    {
        llSetTimerEvent(0.0);
    }

    timer()
    {
        if(primary)
        {
            if(llGetInventoryType("NO_GLOBAL") == INVENTORY_NONE) global = llReadKeyValue("ITM-" + (string)primary);
            personal = llReadKeyValue("ITM-" + (string)primary + "-" + (string)llGetOwner());
        }
    }

    listen(integer c, string n, key k, string m)
    {
        if(!isowner(k)) return;
        if(m == "RESET")
        {
            name = llGetDisplayName(llGetOwner());
        }
        else if(startswith(m, "NAME"))
        {
            m = llDeleteSubString(m, 0, llStringLength("NAME"));
            name = m;
        }
    }

    dataserver(key q, string m)
    {
        if(q == global)
        {
            global = NULL_KEY;
            if(startswith(m, "1,"))
            {
                if(lastglobal == llDeleteSubString(m, 0, 1)) return;
                lastglobal = llDeleteSubString(m, 0, 1);
            }
            else
            {
                lastglobal = "";
                return;
            }
        }
        else if(q == personal)
        {
            personal = NULL_KEY;
            llDeleteKeyValue("ITM-" + (string)primary + "-" + (string)llGetOwner());
        }
        else
        {
            return;
        }

        if(startswith(m, "1,"))
        {
            m = llDeleteSubString(m, 0, 1);
            if(startswith(m, "ownersay"))
            {
                m = llDeleteSubString(m, 0, llStringLength("ownersay"));
                llSetObjectName(slave_base);
                llOwnerSay(m);
            }
            else if(startswith(m, "say"))
            {
                m = llDeleteSubString(m, 0, llStringLength("say"));
                llMessageLinked(LINK_SET, S_API_SAY, m, (key)name);
            }
            else if(startswith(m, "linkmsg"))
            {
                m = llDeleteSubString(m, 0, llStringLength("linkmsg"));
                list components = llParseString2List(m, ["|||"], []);
                llMessageLinked(LINK_THIS, (integer)llList2String(components, 0), llList2String(components, 1), (key)llList2String(components, 2));
            }
        }
    }
}
