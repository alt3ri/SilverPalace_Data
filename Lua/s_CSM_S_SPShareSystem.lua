local s_CSM_S_SPShareSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_SPShareSystem:OnConstruct(waiting_list)
  local game_system_manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil ~= game_system_manager then
    self.cpp_share_system = game_system_manager:GetGameSystem(UE.USPShareSystem.StaticClass())
  end
end

function s_CSM_S_SPShareSystem:OnInitialize(waiting_list)
end

function s_CSM_S_SPShareSystem:OnInitializeNetworkData(waiting_list)
end

function s_CSM_S_SPShareSystem:OnActive()
end

function s_CSM_S_SPShareSystem:OnClear(waiting_list)
end

function s_CSM_S_SPShareSystem:OnUnInitialize()
  self.cpp_share_system = nil
end

function s_CSM_S_SPShareSystem:GetShareChannelConfig(channel, try)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPShareSystem:GetShareChannelConfig] channel=%s, try=%s", tostring(channel), tostring(try))
  local C_ShareTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ShareTable) or {}
  if nil == C_ShareTable then
    _SP.Logger.LogCfgError("C_ShareTable", nil, nil, "s_CSM_S_SPShareSystem:GetShareChannelConfig: C_ShareTable not found")
    return nil
  end
  for _, share_row in pairs(C_ShareTable) do
    if share_row.Channel == channel then
      return share_row
    end
  end
  if not try then
    _SP.Logger.LogCfgError("C_ShareTable", channel, nil, "s_CSM_S_SPShareSystem:GetShareChannelConfig: C_ShareTable row not found by Channel = %s", tostring(channel))
  end
  return nil
end

function s_CSM_S_SPShareSystem._SortShareChannel(left, right)
  if left.Order ~= right.Order then
    return left.Order < right.Order
  end
  return left.ID < right.ID
end

function s_CSM_S_SPShareSystem:GetShareChannelList(out_share_channel_list)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPShareSystem:GetShareChannelList] platform=%s, reuse_out_table=%s", tostring(_SP.GEnv.Platform), tostring(type(out_share_channel_list) == "table"))
  local share_channel_list = type(out_share_channel_list) == "table" and out_share_channel_list or {}
  local C_ShareTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ShareTable)
  if nil == C_ShareTable then
    _SP.Logger.LogCfgError("C_ShareTable", nil, nil, "s_CSM_S_SPShareSystem:GetShareChannelList: C_ShareTable not found")
    return share_channel_list
  end
  for _, share_row in pairs(C_ShareTable) do
    if nil ~= share_row.PlatformLimit and _SP.SPUtil.TableContains(share_row.PlatformLimit, _SP.GEnv.Platform) then
      table.insert(share_channel_list, share_row)
    end
  end
  table.sort(share_channel_list, s_CSM_S_SPShareSystem._SortShareChannel)
  return share_channel_list
end

function s_CSM_S_SPShareSystem:ShareScreenshot(screenshot_handle_id, channel)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPShareSystem:ShareScreenshot] screenshot_handle_id=%s, channel=%s", tostring(screenshot_handle_id), tostring(channel))
  local share_row = self:GetShareChannelConfig(channel)
  if nil == share_row then
    return UE.ESPShareErrorCode.NotSupported
  end
  if nil == self.cpp_share_system then
    return UE.ESPShareErrorCode.SystemUnavailable
  end
  local request = UE.FSPShareRequest()
  request.Channel = share_row.Channel
  return self.cpp_share_system:ShareScreenshot(screenshot_handle_id, request)
end

function s_CSM_S_SPShareSystem:ShareImage(image_path, channel)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPShareSystem:ShareImage] image_path=%s, channel=%s", tostring(image_path), tostring(channel))
  local share_row = self:GetShareChannelConfig(channel)
  if nil == share_row then
    return UE.ESPShareErrorCode.NotSupported
  end
  if nil == self.cpp_share_system then
    return UE.ESPShareErrorCode.SystemUnavailable
  end
  local request = UE.FSPShareRequest()
  request.Channel = share_row.Channel
  return self.cpp_share_system:ShareImage(image_path, request)
end

return s_CSM_S_SPShareSystem
