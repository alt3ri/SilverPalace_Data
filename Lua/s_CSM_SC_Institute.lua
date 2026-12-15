local s_CSM_SC_Institute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ENABLE_DETAIL_LOG = false

local function LogDetail(msg)
  if ENABLE_DETAIL_LOG then
    _SP.Logger.Log("[s_CSM_SC_Institute] " .. msg)
  end
end

function s_CSM_SC_Institute:OnConstruct()
  LogDetail("OnConstruct - \229\188\128\229\167\139\229\136\157\229\167\139\229\140\150\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\231\160\148\231\169\182\230\137\128\231\179\187\231\187\159")
  self._level = 0
  self._exp = 0
  self._claimed_level = 0
  LogDetail(string.format("\229\136\157\229\167\139\231\138\182\230\128\129: level=%d, exp=%d, claimed_level=%d", self._level, self._exp, self._claimed_level))
  self._onInsitituteInfoUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local netMode = _SP.NetWork:IsNetMode()
  LogDetail(string.format("\231\189\145\231\187\156\230\168\161\229\188\143\230\163\128\230\159\165: netMode=%s", tostring(netMode)))
  if not netMode then
    LogDetail("\233\157\158\231\189\145\231\187\156\230\168\161\229\188\143\239\188\140\232\183\179\232\191\135\230\179\168\229\134\140\231\189\145\231\187\156\229\164\132\231\144\134\229\153\168")
  else
    LogDetail("\230\179\168\229\134\140\231\189\145\231\187\156\230\182\136\230\129\175\229\164\132\231\144\134\229\153\168...")
    self.SCInstituteChangeNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SILVER_CREATURE_REWARD_RSP.cmd, self, self.OnInstituteRewardRsp)
    self.SCInstituteChangeNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SILVER_CREATURE_INSTITUTE_CHANGE_NTF.cmd, self, self.OnInstituteChangeNtf)
    LogDetail("\231\189\145\231\187\156\230\182\136\230\129\175\229\164\132\231\144\134\229\153\168\230\179\168\229\134\140\229\174\140\230\136\144")
  end
  LogDetail("OnConstruct - \229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
end

function s_CSM_SC_Institute:OnInitialize()
  LogDetail("OnInitialize - \231\179\187\231\187\159\229\136\157\229\167\139\229\140\150")
end

function s_CSM_SC_Institute:ReqSCInstituteReward()
  if self._level < self._claimed_level then
    _SP.Logger.LogWarn(string.format("[s_CSM_SC_Institute] ReqSCInstituteReward - \230\151\160\230\179\149\232\175\183\230\177\130\229\165\150\229\138\177, \229\189\147\229\137\141\231\173\137\231\186\167=%d, \229\183\178\233\162\134\229\143\150\231\173\137\231\186\167=%d", self._level, self._claimed_level))
    return
  end
  LogDetail(string.format("ReqSCInstituteReward - \232\175\183\230\177\130\230\182\178\233\147\182\231\160\148\231\169\182\230\137\128\229\165\150\229\138\177, \229\189\147\229\137\141\231\173\137\231\186\167=%d, \229\183\178\233\162\134\229\143\150\231\173\137\231\186\167=%d", self._level, self._claimed_level))
  LogDetail("\229\165\150\229\138\177\232\175\183\230\177\130\229\183\178\229\143\145\233\128\129")
end

function s_CSM_SC_Institute:OnInstituteChangeNtf(msg)
  LogDetail("OnInstituteChangeNtf - \230\148\182\229\136\176\231\160\148\231\169\182\230\137\128\228\191\161\230\129\175\229\143\152\230\155\180\233\128\154\231\159\165")
  if msg.institute_info then
    LogDetail(string.format("\230\150\176\230\149\176\230\141\174: level=%d, exp=%d, claimed_level=%d", msg.institute_info.level or 0, msg.institute_info.exp or 0, msg.institute_info.claimed_level or 0))
  else
    _SP.Logger.LogWarn("[s_CSM_SC_Institute] \230\148\182\229\136\176\231\154\132\230\182\136\230\129\175\228\184\173 institute_info \228\184\186\231\169\186")
  end
  self:UpdateInfo(msg.institute_info)
end

function s_CSM_SC_Institute:OnInstituteRewardRsp(msg)
  LogDetail(string.format("OnInstituteRewardRsp - \230\148\182\229\136\176\229\165\150\229\138\177\229\147\141\229\186\148, result=%d, claimed_level=%d", msg.result or -1, msg.claimed_level or 0))
  self:OnRewardRsp(msg)
end

function s_CSM_SC_Institute:OnUnInitialize()
  LogDetail("OnUnInitialize - \229\188\128\229\167\139\229\143\141\229\136\157\229\167\139\229\140\150")
  _SP.NetWork:UnRegisterNetHandler(self.SCInstituteChangeNtfEventID)
  LogDetail("\231\189\145\231\187\156\230\182\136\230\129\175\229\164\132\231\144\134\229\153\168\229\183\178\230\179\168\233\148\128\239\188\140\229\143\141\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
end

function s_CSM_SC_Institute:GetLevel()
  LogDetail(string.format("GetLevel - \232\142\183\229\143\150\231\173\137\231\186\167\228\191\161\230\129\175: level=%d, exp=%d", self._level, self._exp))
  return self._level, self._exp
end

function s_CSM_SC_Institute:RegisterOnInstituteInfoUpdateDelegate(luaobject, callback, ...)
  LogDetail(string.format("RegisterOnInstituteInfoUpdateDelegate - \230\179\168\229\134\140\230\155\180\230\150\176\229\167\148\230\137\152, luaobject=%s", tostring(luaobject)))
  self._onInsitituteInfoUpdateDelegate:Register(luaobject, callback, ...)
end

function s_CSM_SC_Institute:UnRegisterOnInstituteInfoUpdateDelegate(bind_id)
  LogDetail(string.format("UnRegisterOnInstituteInfoUpdateDelegate - \230\179\168\233\148\128\230\155\180\230\150\176\229\167\148\230\137\152, bind_id=%s", tostring(bind_id)))
  self._onInsitituteInfoUpdateDelegate:UnRegister(bind_id)
end

function s_CSM_SC_Institute:CanReward()
  local canReward = self._level > self._claimed_level
  LogDetail(string.format("CanReward - \230\163\128\230\159\165\230\152\175\229\144\166\229\143\175\233\162\134\229\143\150\229\165\150\229\138\177: level=%d, claimed_level=%d, result=%s", self._level, self._claimed_level, tostring(canReward)))
  return canReward
end

function s_CSM_SC_Institute:UpdateInfo(msg)
  local oldLevel = self._level
  local oldExp = self._exp
  local oldClaimedLevel = self._claimed_level
  self._level = msg.level
  self._exp = msg.exp
  self._claimed_level = msg.claimed_level
  LogDetail("UpdateInfo - \230\155\180\230\150\176\231\160\148\231\169\182\230\137\128\228\191\161\230\129\175")
  LogDetail(string.format("\230\151\167\230\149\176\230\141\174: level=%d, exp=%d, claimed_level=%d", oldLevel, oldExp, oldClaimedLevel))
  LogDetail(string.format("\230\150\176\230\149\176\230\141\174: level=%d, exp=%d, claimed_level=%d", self._level, self._exp, self._claimed_level))
  self._onInsitituteInfoUpdateDelegate:Broadcast(self._level, self._exp)
  LogDetail("\230\155\180\230\150\176\229\167\148\230\137\152\229\183\178\229\185\191\230\146\173")
end

function s_CSM_SC_Institute:OnRewardRsp(msg)
  LogDetail("OnRewardRsp - \229\164\132\231\144\134\229\165\150\229\138\177\229\147\141\229\186\148")
  if 0 ~= msg.result then
    _SP.Logger.LogError(string.format("[s_CSM_SC_Institute] OnRewardRsp - \233\162\134\229\143\150\229\165\150\229\138\177\229\164\177\232\180\165, result=%d, \229\189\147\229\137\141\231\173\137\231\186\167=%d, \229\183\178\233\162\134\229\143\150\231\173\137\231\186\167=%d", msg.result, self._level, self._claimed_level))
    return
  end
  local oldClaimedLevel = self._claimed_level
  self._claimed_level = msg.claimed_level
  LogDetail(string.format("\229\165\150\229\138\177\233\162\134\229\143\150\230\136\144\229\138\159, claimed_level: %d -> %d", oldClaimedLevel, self._claimed_level))
  LogDetail(string.format("\229\189\147\229\137\141\231\138\182\230\128\129: level=%d, exp=%d, claimed_level=%d", self._level, self._exp, self._claimed_level))
  self._onInsitituteInfoUpdateDelegate:Broadcast(self._level, self._exp)
  LogDetail("\229\165\150\229\138\177\229\147\141\229\186\148\229\164\132\231\144\134\229\174\140\230\136\144\239\188\140\230\155\180\230\150\176\229\167\148\230\137\152\229\183\178\229\185\191\230\146\173")
end

return s_CSM_SC_Institute
