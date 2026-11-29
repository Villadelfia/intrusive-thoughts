#include <IT/globals.lsl>
integer configured = FALSE;
list setkeys = [];

default
{
    state_entry()
    {
        debug("[state_entry] Script start");
        llListen(COMMAND_CHANNEL, "", NULL_KEY, "");
    }

    link_message(integer sender_num, integer num, string str, key id)
    {
        if(num == M_API_CONFIG_DONE)
        {
            configured = TRUE;
        }
    }

    attach(key id)
    {
        if(id)
        {
            setkeys = [];
        }
        else
        {
            integer n = llGetListLength(setkeys);
            while(~--n) llDeleteKeyValue(llList2String(setkeys, n));
            setkeys = [];
        }
    }

    listen(integer c, string n, key id, string m)
    {
        if(llGetOwnerKey(id) != llGetOwner()) return;
        if(!configured) return;
        if(m == "summonall")
        {
            string region = llGetRegionName();
            vector p = llGetPos();
            string x = (string)((integer)p.x);
            string y = (string)((integer)p.y);
            string z = (string)((integer)p.z+1);
            string k = "ITM-" + (string)llGetOwner();
            llUpdateKeyValue(k, "ownersay @tploc=y,unsit=y,tpto:" + region + "/" + x + "/" + y + "/" + z + "=force", FALSE, "");
            if(llListFindList(setkeys, [k]) == -1) setkeys += [k];
            llSetObjectName(master_base);
            llOwnerSay("Summoning all slaves gridwide to your position.");
            llSetTimerEvent(30.0);
        }
        else if(startswith(m, "summon-"))
        {
            m = llDeleteSubString(m, 0, llStringLength("summon"));
            key who = (key)llGetSubString(m, 0, 35);
            m = llDeleteSubString(m, 0, 35);
            m = llStringTrim(m, STRING_TRIM);
            if(who)
            {
                string region = llGetRegionName();
                vector p = llGetPos();
                string x = (string)((integer)p.x);
                string y = (string)((integer)p.y);
                string z = (string)((integer)p.z+1);
                string k = "ITM-" + (string)llGetOwner() + "-" + (string)who;
                llUpdateKeyValue(k, "ownersay @tploc=y,unsit=y,tpto:" + region + "/" + x + "/" + y + "/" + z + "=force", FALSE, "");
                if(llListFindList(setkeys, [k]) == -1) setkeys += [k];
                llSetObjectName(master_base);
                llOwnerSay("Summoning secondlife:///app/agent/" + (string)who + "/inspect");
                llSetTimerEvent(30.0);
            }
        }
        else if(startswith(m, "ownersayall "))
        {
            m = llDeleteSubString(m, 0, llStringLength("ownersayall"));
            string k = "ITM-" + (string)llGetOwner();
            llUpdateKeyValue(k, "ownersay " + m, FALSE, "");
            if(llListFindList(setkeys, [k]) == -1) setkeys += [k];
            llSetObjectName(master_base);
            llOwnerSay("Saying to all slaves: " + m);
            llSetTimerEvent(30.0);
        }
        else if(startswith(m, "ownersay-"))
        {
            m = llDeleteSubString(m, 0, llStringLength("ownersay"));
            key who = (key)llGetSubString(m, 0, 35);
            m = llDeleteSubString(m, 0, 35);
            m = llStringTrim(m, STRING_TRIM);
            if(who)
            {
                string k = "ITM-" + (string)llGetOwner() + "-" + (string)who;
                llUpdateKeyValue(k, "ownersay " + m, FALSE, "");
                if(llListFindList(setkeys, [k]) == -1) setkeys += [k];
                llSetObjectName(master_base);
                llOwnerSay("Saying to secondlife:///app/agent/" + (string)who + "/inspect: " + m);
                llSetTimerEvent(30.0);
            }
        }
        else if(startswith(m, "sayall "))
        {
            m = llDeleteSubString(m, 0, llStringLength("sayall"));
            string k = "ITM-" + (string)llGetOwner();
            llUpdateKeyValue(k, "say " + m, FALSE, "");
            if(llListFindList(setkeys, [k]) == -1) setkeys += [k];
            llSetObjectName(master_base);
            llOwnerSay("Having all slaves say: " + m);
            llSetTimerEvent(30.0);
        }
        else if(startswith(m, "say-"))
        {
            m = llDeleteSubString(m, 0, llStringLength("say"));
            key who = (key)llGetSubString(m, 0, 35);
            m = llDeleteSubString(m, 0, 35);
            m = llStringTrim(m, STRING_TRIM);
            if(who)
            {
                string k = "ITM-" + (string)llGetOwner() + "-" + (string)who;
                llUpdateKeyValue(k, "say " + m, FALSE, "");
                if(llListFindList(setkeys, [k]) == -1) setkeys += [k];
                llSetObjectName(master_base);
                llOwnerSay("Having secondlife:///app/agent/" + (string)who + "/inspect say: " + m);
                llSetTimerEvent(30.0);
            }
        }
    }

    timer()
    {
        llSetTimerEvent(0.0);
        if(setkeys != [])
        {
            integer n = llGetListLength(setkeys);
            while(~--n) llDeleteKeyValue(llList2String(setkeys, n));
            setkeys = [];
        }
    }
}