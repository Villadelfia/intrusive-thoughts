#include <IT/globals.lsl>
#define MENU_ROOT            0 
#define MENU_WORN_ROOT       1
#define MENU_FOCUS_ROOT      2
#define MENU_SLAVES_ROOT     3
#define MENU_WORN_TOP        4
#define MENU_WORN_RENAME     5
#define MENU_WORN_IM         6
#define MENU_WORN_VISION     7
#define MENU_WORN_HEARING    8
#define MENU_WORN_SPEECH     9
#define MENU_WORN_DAZING     10
#define MENU_WORN_CAMERA     11
#define MENU_WORN_INVENTORY  12
#define MENU_WORN_WORLD      13
#define MENU_FOCUS_TOP       14
#define MENU_SLAVE_SUMMON    15

integer menustate = MENU_ROOT;
list balls = [];
key targetball;
key targetavatar;
string targetdesc;
string targetprefix;
string targetrestrictions;
list foci = [];
list focinames = [];
key targetfocus;
integer targetaccuracy;
integer targetrotpos;
integer targetmode;
string dsreason;
key ds;

givemenu()
{
    if(menustate != MENU_FOCUS_TOP) stoppreview();
    list buttons = [];
    string msg = "";
    if(menustate == MENU_ROOT)
    {
        msg = "Which of these do you want easier menus for?\n\n1. Worn objects.\n2. Focus targets.\n3. IT Slave features.\n4. Get IT redelivery/update.";
        buttons = ["1", "2", "3", "4", " ", " ", " ", " ", " ", " ", " ", "CLOSE"];
        llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_ROOT)
    {
        purgeballs();
        if(balls == [])
        {
            msg = "You're not wearing anyone, or they're sitting on outdated IT 'balls', for example from older furniture.";
            buttons = ["OK"];
            llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
        }
        else if(llGetListLength(balls) == 1)
        {
            getballdetails(llList2Key(balls, 0));
            menustate = MENU_WORN_TOP;
            givemenu();
        }
        else
        {
            integer i = 0;
            integer n = llGetListLength(balls);
            string desc;
            msg = "Which object do you want to change settings for:\n";
            while(i < 12 && i < n)
            {
                desc = llList2String(llParseString2List(llList2String(llGetObjectDetails(llList2Key(balls, i), [OBJECT_DESC]), 0), [";"], []), 2);
                msg += "\n" + (string)(i+1) + ". " + desc + ".";
                buttons += [(string)(i+1)];
                i++;
            }
            while(llGetListLength(buttons) < 11) buttons += [" "];
            if(llGetListLength(buttons) == 11) buttons += ["BACK"];
            llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
        }
    }
    else if(menustate == MENU_WORN_TOP)
    {
        getballdetails(targetball);
        llDialog(llGetOwner(), "Editing your " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\n1. Rename.\n2. IM options.\n3. Vision options.\n4. Hearing options.\n5. Speech options.\n6. Dazing options.\n7. Camera options.\n8. Inventory options.\n9. World options.\n10. Toggle visibility.\n11. Release.", orderbuttons(["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_RENAME)
    {
        llTextBox(llGetOwner(), "Rename your " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect) to what? (Leave empty to cancel.)", HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_IM)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 0);
        llDialog(llGetOwner(), "IM options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. No starting IMs.\n2. No sending IMs.\n3. No IMs.", orderbuttons(["0", "1", "2", "3", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_VISION)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 1);
        llDialog(llGetOwner(), "Vision options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. Dark 10m.\n2. Light 10m.\n3. Dark 5m.\n4. Light 5m.\n5. Dark 2m.\n6. Light 2m.\n7. Dark 0.5m.\n8. Light 0.5m.\n9. Blind.", orderbuttons(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_HEARING)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 2);
        llDialog(llGetOwner(), "Hearing options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. Only hear wearer and other worn objects.\n2. Only hear wearer.\n3. Deaf.", orderbuttons(["0", "1", "2", "3", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_SPEECH)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 3);
        llDialog(llGetOwner(), "Speech options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. Can only speak to wearer and other worn objects, can emote in public.\n2. No longer capable of emotes.\n3. Completely mute.", orderbuttons(["0", "1", "2", "3", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_DAZING)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 4);
        llDialog(llGetOwner(), "Dazing options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. Location and people hidden.", orderbuttons(["0", "1", " ", " ", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_CAMERA)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 5);
        llDialog(llGetOwner(), "Camera options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. Camera focused on you.", orderbuttons(["0", "1", " ", " ", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_INVENTORY)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 6);
        llDialog(llGetOwner(), "Inventory options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. No inventory access.", orderbuttons(["0", "1", " ", " ", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_WORN_WORLD)
    {
        string setting = llList2String(llParseString2List(targetrestrictions, [","], []), 7);
        llDialog(llGetOwner(), "World options for " + targetdesc + " (secondlife:///app/agent/"+(string)targetavatar+"/inspect)\n\nCurrent setting: " + setting + ".\n\n0. No restrictions.\n1. No world interaction.", orderbuttons(["0", "1", " ", " ", " ", " ", " ", " ", " ", " ", " ", "BACK"]), HELPER_CHANNEL);
    }
    else if(menustate == MENU_FOCUS_ROOT)
    {
        scanfoci();
        if(foci == [])
        {
            msg = "You're not wearing any focus targets, or they're outdated.";
            buttons = ["OK"];
            llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
        }
        else if(llGetListLength(foci) == 1)
        {
            targetfocus = llList2Key(foci, 0);
            targetaccuracy = 2;
            targetmode = contains(llList2String(llGetObjectDetails(targetfocus, [OBJECT_NAME]), 0), "[m]");
            targetrotpos = FALSE;
            menustate = MENU_FOCUS_TOP;
            givemenu();
        }
        else
        {
            integer i = 0;
            integer n = llGetListLength(focinames);
            string desc;
            msg = "Which focus target do you want to change settings for:\n";
            while(i < 12 && i < n)
            {
                desc = llList2String(focinames, i);
                msg += "\n" + (string)(i+1) + ". " + desc + ".";
                buttons += [(string)(i+1)];
                i++;
            }
            while(llGetListLength(buttons) < 11) buttons += [" "];
            if(llGetListLength(buttons) == 11) buttons += ["BACK"];
            llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
        }
    }
    else if(menustate == MENU_FOCUS_TOP)
    {
        llRegionSayTo(targetfocus, 5, (string)targetfocus + "a" + (string)targetaccuracy);
        msg = "Focus: " + normalizename(llList2String(llGetObjectDetails(targetfocus, [OBJECT_NAME]), 0)) + "\n";
        if(targetaccuracy == 0) msg += "Accuracy: Fine (1cm/2.5°)\n";
        if(targetaccuracy == 1) msg += "Accuracy: Medium (5cm/10°)\n";
        if(targetaccuracy == 2) msg += "Accuracy: Coarse (10cm/25°)\n";
        targetmode = contains(llList2String(llGetObjectDetails(targetfocus, [OBJECT_NAME]), 0), "[m]");
        if(targetmode) msg += "Mode: Focus is in multi mode. Editing the standing/sitting view depending on if you're standing/sitting.\n\n";
        else           msg += "Mode: Focus is in single mode. View won't change if you sit/stand.\n\n";
        if(targetrotpos) msg += "Editing camera rotation.\n\n";
        else             msg += "Editing camera position.\n\n";
        msg += "Click [secondlife:///app/chat/5/" + llEscapeURL((string)targetfocus + "lock") + " here] to toggle the focus target being locked onto you.";
        if(targetrotpos) buttons += ["EDIT POS"];
        else             buttons += ["EDIT ROT"];
        if(targetaccuracy == 0) buttons += ["GO MED"];
        if(targetaccuracy == 1) buttons += ["GO COARSE"];
        if(targetaccuracy == 2) buttons += ["GO FINE"];
        buttons += ["SWAP MODE", "X-", "Y-", "Z-", "X+", "Y+", "Z+", "ZOOM-", "ZOOM+", "BACK"];
        llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
    }
    else if(menustate == MENU_SLAVES_ROOT)
    {
        msg = "Slave features:\n\n1. Summon all slaves on region.\n2. Summon all slaves gridwide.\n3. Summon specific slave gridwide.\n\nPress the programming button (looks like a page) on the Master HUD for more options.";
        buttons = ["1", "2", "3", " ", " ", " ", " ", " ", " ", " ", " ", "BACK"];
        llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
    }
    else if(menustate == MENU_SLAVE_SUMMON)
    {
        llTextBox(llGetOwner(), "Who do you want to summon? This can be a uuid or a username. Leave empty to cancel.", HELPER_CHANNEL);
    }
    else
    {
        msg = "Sorry, this part of the control helper hud hasn't been implemented yet.";
        buttons = ["OK"];
        llDialog(llGetOwner(), msg, orderbuttons(buttons), HELPER_CHANNEL);
    }
}

getballdetails(key ball)
{
    targetball = ball;
    list desc = llParseString2List(llList2String(llGetObjectDetails(targetball, [OBJECT_DESC]), 0), [";"], []);
    targetprefix = llList2String(desc, 1);
    targetdesc = llList2String(desc, 2);
    targetrestrictions = llList2String(desc, 3);
    targetavatar = NULL_KEY;
    list agents = llGetAgentList(AGENT_LIST_REGION, []);
    integer n = llGetListLength(agents);
    while(~--n)
    {
        if(targetball == llList2Key(llGetObjectDetails(llList2Key(agents, n), [OBJECT_ROOT]), 0))
        {
            targetavatar = llList2Key(agents, n);
            return;
        }
    }
}

purgeballs()
{
    if(balls != [])
    {
        integer l = llGetListLength(balls);
        while(~--l)
        {
            if(!startswith(llList2String(llGetObjectDetails(llList2Key(balls, l), [OBJECT_DESC]), 0), (string)llGetOwner()))
            {
                balls = llDeleteSubList(balls, l, l);
            }
        }
    }
}

scanfoci()
{
    foci = [];
    focinames = [];
    list uuids = llGetAttachedList(llGetOwner());
    integer n = llGetListLength(uuids);
    list data = [];
    while(~--n)
    {
        data = llGetObjectDetails(llList2Key(uuids, n), [OBJECT_DESC, OBJECT_NAME]);
        if(contains(llList2String(data, 0), "setcam_focus"))
        {
            foci += [llList2Key(uuids, n)];
            focinames += [normalizename(llList2String(data, 1))];
        }
    }
}

stoppreview()
{
    if(targetfocus) llRegionSayTo(targetfocus, 5, (string)targetfocus + "preview");
}

string normalizename(string n)
{
    if(contains(n, "[m]"))
    {
        if(startswith(n, "Intrusive Thoughts Focus Target")) 
        {
            return "Intrusive Thoughts Focus Target";
        }
        else
        {
            n = llReplaceSubString(n, "[m]", "", 0);
            n = llReplaceSubString(n, ";sit", "", -1);
            n = llReplaceSubString(n, ";stand", "", -1);
            n = llStringTrim(n, STRING_TRIM);
            return n;
        }
    }
    else
    {
        return n;
    }
}

default
{
    attach(key id)
    {
        if(id) llResetScript();
    }

    state_entry()
    {
        llListen(MANTRA_CHANNEL, "", NULL_KEY, "");
        llListen(HELPER_CHANNEL, "", llGetOwner(), "");
        llOwnerSay("Click me to get a menu that'll help you with some of the fiddlier parts of IT.");
        llSetTimerEvent(5.0);
    }

    touch_end(integer num_detected)
    {
        menustate = MENU_ROOT;
        givemenu();
    }

    listen(integer c, string n, key id, string m)
    {
        if(c == MANTRA_CHANNEL)
        {
            if(m == "ball_owned")
            {
                integer i = llListFindList(balls, [id]);
                if(i == -1) balls += [id];
            }
            else if(m == "ball_disowned")
            {
                integer i = llListFindList(balls, [id]);
                if(i != -1) balls = llDeleteSubList(balls, i, i);
            }
        }
        else if(c == HELPER_CHANNEL)
        {
            m = llStringTrim(m, STRING_TRIM);
            if(m == "" && menustate != MENU_WORN_RENAME && menustate != MENU_SLAVE_SUMMON)
            {
                givemenu();
                return;
            }

            if(menustate == MENU_ROOT)
            {
                if(m == "CLOSE") return;
                if(m == "1") menustate = MENU_WORN_ROOT;
                if(m == "2") menustate = MENU_FOCUS_ROOT;
                if(m == "3") menustate = MENU_SLAVES_ROOT;
                if(m == "4") llSay(COMMAND_CHANNEL, "update");
                givemenu();
            }
            else if(menustate == MENU_WORN_ROOT)
            {
                if(m == "OK" || m == "BACK")
                {
                    menustate = MENU_ROOT;
                    givemenu();
                    return;
                }

                integer i = ((integer)m)-1;
                getballdetails(llList2Key(balls, i));
                menustate = MENU_WORN_TOP;
                givemenu();
            }
            else if(menustate == MENU_WORN_TOP)
            {
                if(m == "BACK" || m == "11")
                {
                    if(m == "11") llSay(COMMAND_CHANNEL, "release " + (string)targetavatar);
                    if(llGetListLength(balls) < 2)
                    {
                        menustate = MENU_ROOT;
                        givemenu();
                        return;
                    }
                    else
                    {
                        menustate = MENU_WORN_ROOT;
                        givemenu();
                        return;
                    }
                }

                if(m == "1")       menustate = MENU_WORN_RENAME;
                else if(m == "2")  menustate = MENU_WORN_IM;
                else if(m == "3")  menustate = MENU_WORN_VISION;
                else if(m == "4")  menustate = MENU_WORN_HEARING;
                else if(m == "5")  menustate = MENU_WORN_SPEECH;
                else if(m == "6")  menustate = MENU_WORN_DAZING;
                else if(m == "7")  menustate = MENU_WORN_CAMERA;
                else if(m == "8")  menustate = MENU_WORN_INVENTORY;
                else if(m == "9")  menustate = MENU_WORN_WORLD;
                else if(m == "10") llRegionSayTo(targetball, 5, targetprefix + "invis");
                givemenu();
            }
            else if(menustate >= MENU_WORN_RENAME && menustate <= MENU_WORN_WORLD)
            {
                if(m == "BACK" || m == "")
                {
                    menustate = MENU_WORN_TOP;
                    givemenu();
                    return;
                }

                string prefix;
                if(menustate == MENU_WORN_RENAME)         prefix = "name ";
                else if(menustate == MENU_WORN_IM)        prefix = "im";
                else if(menustate == MENU_WORN_VISION)    prefix = "vi";
                else if(menustate == MENU_WORN_HEARING)   prefix = "he";
                else if(menustate == MENU_WORN_SPEECH)    prefix = "sp";
                else if(menustate == MENU_WORN_DAZING)    prefix = "da";
                else if(menustate == MENU_WORN_CAMERA)    prefix = "ca";
                else if(menustate == MENU_WORN_INVENTORY) prefix = "in";
                else if(menustate == MENU_WORN_WORLD)     prefix = "wo";
                llRegionSayTo(targetball, 5, targetprefix + prefix + m);
                menustate = MENU_WORN_TOP;
                givemenu();
            }
            else if(menustate == MENU_FOCUS_ROOT)
            {
                if(m == "OK" || m == "BACK")
                {
                    menustate = MENU_ROOT;
                    givemenu();
                    return;
                }

                integer i = ((integer)m)-1;
                targetfocus = llList2Key(foci, i);
                targetaccuracy = 2;
                targetmode = contains(llList2String(llGetObjectDetails(targetfocus, [OBJECT_NAME]), 0), "[m]");
                targetrotpos = FALSE;
                menustate = MENU_FOCUS_TOP;
                givemenu();
            }
            else if(menustate == MENU_FOCUS_TOP)
            {
                if(m == "BACK")
                {
                    scanfoci();
                    if(llGetListLength(foci) < 2)
                    {
                        menustate = MENU_ROOT;
                        givemenu();
                        return;
                    }
                    else
                    {
                        menustate = MENU_FOCUS_ROOT;
                        givemenu();
                        return;
                    }
                }

                if(m == "GO FINE") targetaccuracy = 0;
                if(m == "GO MED") targetaccuracy = 1;
                if(m == "GO COARSE") targetaccuracy = 2;
                if(m == "EDIT POS") targetrotpos = FALSE;
                if(m == "EDIT ROT") targetrotpos = TRUE;
                if(m == "ZOOM-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "bigger");
                if(m == "ZOOM+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "smaller");
                if(m == "SWAP MODE") {
                    llRegionSayTo(targetfocus, 5, (string)targetfocus + "swap");
                    llSleep(0.5);
                }

                if(targetrotpos)
                {
                    if(m == "X-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "rx-");
                    if(m == "X+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "rx+");
                    if(m == "Y-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "ry-");
                    if(m == "Y+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "ry+");
                    if(m == "Z-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "rz-");
                    if(m == "Z+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "rz+");
                }
                else
                {
                    if(m == "X-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "x-");
                    if(m == "X+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "x+");
                    if(m == "Y-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "y-");
                    if(m == "Y+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "y+");
                    if(m == "Z-") llRegionSayTo(targetfocus, 5, (string)targetfocus + "z-");
                    if(m == "Z+") llRegionSayTo(targetfocus, 5, (string)targetfocus + "z+");
                }

                givemenu();
            }
            else if(menustate == MENU_SLAVES_ROOT)
            {
                if(m == "OK" || m == "BACK")
                {
                    menustate = MENU_ROOT;
                    givemenu();
                    return;
                }

                if(m == "1") llSay(COMMAND_CHANNEL, "summon");
                if(m == "2") llSay(COMMAND_CHANNEL, "summonall");
                if(m == "3") menustate = MENU_SLAVE_SUMMON;

                givemenu();
            }
            else if(menustate == MENU_SLAVE_SUMMON)
            {
                if(m == "")
                {
                    menustate = MENU_SLAVES_ROOT;
                    givemenu();
                    return;
                }

                key who = (key)m;
                if(who) {
                    llSay(COMMAND_CHANNEL, "summon-" + (string)who);
                } else {
                    ds = llRequestUserKey(who);
                    dsreason = "summon";
                }

                menustate = MENU_SLAVES_ROOT;
                givemenu();
            }
            else
            {
                menustate = MENU_ROOT;
                givemenu();
            }
        }
    }

    dataserver(key q, string d) 
    {
        if(q != ds) return;
        ds = NULL_KEY;
        if(dsreason == "summon")
        {
            key k = (key)d;
            if(k)
            {
                llSay(COMMAND_CHANNEL, "summon-" + (string)k);
            }
        }
    }

    timer()
    {
        purgeballs();
    }
}