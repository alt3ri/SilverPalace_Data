local s_UINT_FNW_PreciousAward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_PreciousAward:OnConstruct()
end

function s_UINT_FNW_PreciousAward:OnInitialize()
  local PreciousAwardShowModule = self:GetOtherSubModule("PreciousAwardShow")
  if nil ~= PreciousAwardShowModule then
    self.PreciousAwardDispatcherSystem = PreciousAwardShowModule:GetSubModuleSystem("Dispatcher")
    self.DefaultAwardDispatcherSystem = PreciousAwardShowModule:GetSubModuleSystem("DefaultAwardDispatcher")
  end
end

function s_UINT_FNW_PreciousAward:OnUnInitialize()
end

function s_UINT_FNW_PreciousAward:BuildPreciousAward(item_id, is_new, convert_items, extra_items)
  return {
    item_id = item_id,
    is_new = not not is_new,
    item_count = 2,
    repeat_convert = convert_items or {},
    extra_items = extra_items or {}
  }
end

function s_UINT_FNW_PreciousAward:NotifyPreciousAward(precious_award_list, reason)
  if self.PreciousAwardDispatcherSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_PreciousAward:NotifyPreciousAward: System \"Dispatcher\" not found !")
    return
  end
  local Notify_PreciousAwardShowData = rawget(self.PreciousAwardDispatcherSystem, "_Notify_PreciousAwardShowData")
  if type(Notify_PreciousAwardShowData) ~= "function" then
    _SP.Logger.LogWarn("s_UINT_FNW_PreciousAward:NotifyPreciousAward: Function \"_Notify_PreciousAwardShowData\" not found !")
    return
  end
  self.ParentSubModule:Call(self.PreciousAwardDispatcherSystem, Notify_PreciousAwardShowData, {items = precious_award_list, source = reason})
end

function s_UINT_FNW_PreciousAward:BuildDefaultItemAward()
  local items = {
    71602073,
    14200001,
    14120011,
    14050011
  }
  local msgTb = {}
  for _, item in pairs(items) do
    msgTb[#msgTb + 1] = self:BuildPreciousAward(item, false, {
      {item_id = 12031002, count = 1}
    }, {item_id = 60100001, count = 1})
  end
  return {
    result = 0,
    items = msgTb,
    type = _SP.MsgEnum.EnmAwardShowType.ENM_AST_SCREEN,
    source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_SHOP
  }
end

function s_UINT_FNW_PreciousAward:NotifyDefaultAward(award_list, reason)
  if self.DefaultAwardDispatcherSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_PreciousAward:NotifyPreciousAward: System \"Dispatcher\" not found !")
    return
  end
  local Notify_PreciousAwardShowData = rawget(self.DefaultAwardDispatcherSystem, "_Notify_DefaultAwardShowData")
  if type(Notify_PreciousAwardShowData) ~= "function" then
    _SP.Logger.LogWarn("s_UINT_FNW_PreciousAward:NotifyAnythingAward: Function \"_Notify_DefaultAwardShowData\" not found !")
    return
  end
  self.ParentSubModule:Call(self.DefaultAwardDispatcherSystem, Notify_PreciousAwardShowData, award_list)
  local Notify_SidePanelShow = rawget(self.DefaultAwardDispatcherSystem, "_Notify_SidePanelShow")
  if type(Notify_SidePanelShow) ~= "function" then
    _SP.Logger.LogWarn("s_UINT_FNW_PreciousAward:NotifyAnythingAward: Function \"_Notify_SidePanelShow\" not found !")
    return
  end
  self.ParentSubModule:Call(self.DefaultAwardDispatcherSystem, Notify_SidePanelShow, award_list)
end

return s_UINT_FNW_PreciousAward
