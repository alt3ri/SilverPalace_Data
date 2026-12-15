local s_BW_H_HouseGrade = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseGrade:OnConstruct()
  self.CurrentGrade = 0
  self.CurrentExp = 0
  self.ExpChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GradeUpDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Handle_GradeUp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UPGRADE_HOUSE_SYS_RSP.cmd, self, self._onHouseGradeUpResponse)
end

function s_BW_H_HouseGrade:OnInitializeNetworkData(WaitingList)
end

function s_BW_H_HouseGrade:OnInitialize()
end

function s_BW_H_HouseGrade:OnUnInitialize()
  if self.ExpChangeDelegate then
    self.ExpChangeDelegate:RemoveAll()
    self.ExpChangeDelegate = nil
  end
  if self.GradeUpDelegate then
    self.GradeUpDelegate:RemoveAll()
    self.GradeUpDelegate = nil
  end
  if self.Handle_GradeUp then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_GradeUp)
    self.Handle_GradeUp = nil
  end
end

function s_BW_H_HouseGrade:OnOtherHouseSysInfoChange(HouseSysInfo, IsInit)
  self:ProcessHouseSysInfoChange(HouseSysInfo, IsInit)
end

function s_BW_H_HouseGrade:ProcessHouseSysInfoChange(HouseSysInfo, IsInit)
  if not HouseSysInfo then
    return
  end
  if IsInit then
    self.CurrentGrade = HouseSysInfo.level
    self.CurrentExp = HouseSysInfo.exp
    return
  end
  local OldGrade = self.CurrentGrade
  local OldExp = self.CurrentExp
  self.CurrentGrade = HouseSysInfo.level
  self.CurrentExp = HouseSysInfo.exp
  if OldExp ~= self.CurrentExp and OldGrade == self.CurrentGrade then
    self.ExpChangeDelegate:Broadcast(self.CurrentExp, OldExp)
  end
  return OldGrade
end

function s_BW_H_HouseGrade:Req_GradeUp()
  local reqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UPGRADE_HOUSE_SYS_REQ, reqBody, false)
end

function s_BW_H_HouseGrade:_onHouseGradeUpResponse(msg)
  if self.ParentSubModule.HouseSystemInfoSys then
    self.ParentSubModule.HouseSystemInfoSys:SyncLatestServerHouseSnapshot(msg.house_sys_info)
  end
  local OldGrade = self:ProcessHouseSysInfoChange(msg.house_sys_info, false)
  self.GradeUpDelegate:Broadcast(self.CurrentGrade, OldGrade)
end

function s_BW_H_HouseGrade:GetCurrentMaxExp()
  local HouseGradeInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable)
  local UpgradeInfo = HouseGradeInfo[self.CurrentGrade]
  if not UpgradeInfo then
    return 0
  end
  return UpgradeInfo.HouseExp
end

return s_BW_H_HouseGrade
