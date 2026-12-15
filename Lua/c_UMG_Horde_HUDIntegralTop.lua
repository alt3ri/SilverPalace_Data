local c_UMG_Horde_HUDIntegralTop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Horde_HUDIntegralTop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Main_TextStartAnim = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Main_BoxStartAnimVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Main_BoxScoreVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Main_ScoreTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.SysDungeonsFightUI = self.ParentSubModule:GetSubModuleSystem("ZombieWaveFightUI")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if self.RepeatableDungeonSystemModule then
    self.OnKillCountChangeHandle = self.RepeatableDungeonSystemModule:RegisterZombieWaveKillCountChange(self, self.OnKillCountChange)
  end
  self:SetWidgetLuaBindingLocalizedText("Main_TextStartAnim", 1010600002)
  self:SetWidgetLuaBindingLocalizedText("Main_ScoreTitle", 1930600002)
end

function c_UMG_Horde_HUDIntegralTop:OnUnInitialize()
  self.AnimStartInTimer = nil
  self.AnimStartOutTimer = nil
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.OnKillCountChangeHandle then
    self.RepeatableDungeonSystemModule:UnregisterZombieWaveKillCountChange(self.OnKillCountChangeHandle)
  end
end

function c_UMG_Horde_HUDIntegralTop:OnShow()
  local bNeedPlayAnimStart = self.SysDungeonsFightUI:GetOnShowInfo()
  if not bNeedPlayAnimStart then
    return
  end
  self.SysDungeonsFightUI:SetbNeedPlayAnimStart(false)
  self:OnShowKillCount()
  self:SetWidgetLuaBindingValue("Main_BoxStartAnimVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Main_BoxScoreVisi", UE.ESlateVisibility.Collapsed)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_Dungeon_Start.HUD_Appear_In)
  self.AnimStartInTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimStartInTimer:Bind(self, self.EndAnimStartInEvent)
  local AnimEndTime = self.WidgetBP.UMG_Dungeon_Start.HUD_Appear_In:GetEndTime()
  self.AnimStartInTimer:Start(false, AnimEndTime)
end

function c_UMG_Horde_HUDIntegralTop:EndAnimStartInEvent()
  _SP.Logger.Log("c_UMG_Horde_HUDIntegralTop:EndAnimStartInEvent")
  self.AnimStartInTimer = nil
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_Dungeon_Start.HUD_Disappear_Out)
  self.AnimStartOutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimStartOutTimer:Bind(self, self.EndAnimStartOutEvent)
  local AnimEndTime = self.WidgetBP.UMG_Dungeon_Start.HUD_Disappear_Out:GetEndTime()
  self.AnimStartOutTimer:Start(false, AnimEndTime)
end

function c_UMG_Horde_HUDIntegralTop:EndAnimStartOutEvent()
  _SP.Logger.Log("c_UMG_Horde_HUDIntegralTop:EndAnimStartOutEvent")
  self.AnimStartOutTimer = nil
  self:SetWidgetLuaBindingValue("Main_BoxStartAnimVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Main_BoxScoreVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Integral_In)
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Horde_HUDIntegralTop:OnCoreTick(DeltaTime)
  if self.AnimStartInTimer then
    self.AnimStartInTimer:TickEvent(DeltaTime)
  end
  if self.AnimStartOutTimer then
    self.AnimStartOutTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Horde_HUDIntegralTop:OnShowKillCount()
  self:OnKillCountChange(nil, 0, 0)
  local DungeonId = self.SysDungeonsFightUI:GetCurDungeonId()
  local P_HordeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HordeTable, DungeonId)
  if not P_HordeTableInfo then
    _SP.Logger.LogCfgError("P_HordeTable", DungeonId, nil, "c_UMG_Horde_HUDIntegralTop:OnKillCountChange   get P_HordeTable Info Failed By  DungeonId:%d", DungeonId)
    return false
  end
  local KillConditon = P_HordeTableInfo.KillConditon
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", tostring(KillConditon[1]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", tostring(KillConditon[2]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", tostring(KillConditon[3]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", tostring(KillConditon[1]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", tostring(KillConditon[2]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", tostring(KillConditon[3]))
end

function c_UMG_Horde_HUDIntegralTop:OnKillCountChange(DungeonID, KillCount, KillStar)
  local CurDungeonId = self.SysDungeonsFightUI:GetCurDungeonId()
  if DungeonID and CurDungeonId ~= DungeonID then
    return
  end
  if 0 == KillCount then
    self.WidgetBP.FlipNumber:SetCurValue(KillCount)
  else
    self.WidgetBP.FlipNumber:SetTargetValue(KillCount)
  end
  local P_HordeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HordeTable, CurDungeonId)
  if not P_HordeTableInfo then
    _SP.Logger.LogCfgError("P_HordeTable", CurDungeonId, nil, "c_UMG_Horde_HUDIntegralTop:OnKillCountChange   get P_HordeTable Info Failed By  DungeonId:%d", CurDungeonId)
    return false
  end
  local StarProgressVal1, StarProgressVal2, StarProgressVal3 = 0, 0, 0
  local StarIconStateVal1, StarIconStateVal2, StarIconStateVal3 = 0, 0, 0
  if KillStar < 1 then
    StarProgressVal1 = KillCount / P_HordeTableInfo.KillConditon[1]
  elseif KillStar < 2 then
    StarProgressVal1 = 1
    KillCount = KillCount - P_HordeTableInfo.KillConditon[1]
    StarProgressVal2 = KillCount / (P_HordeTableInfo.KillConditon[2] - P_HordeTableInfo.KillConditon[1])
    StarIconStateVal1 = 1
  elseif KillStar < 3 then
    StarProgressVal1 = 1
    StarProgressVal2 = 1
    KillCount = KillCount - P_HordeTableInfo.KillConditon[2]
    StarProgressVal3 = KillCount / (P_HordeTableInfo.KillConditon[3] - P_HordeTableInfo.KillConditon[2])
    StarIconStateVal1 = 1
    StarIconStateVal2 = 1
  else
    StarProgressVal1 = 1
    StarProgressVal2 = 1
    StarProgressVal3 = 1
    StarIconStateVal1 = 1
    StarIconStateVal2 = 1
    StarIconStateVal3 = 1
  end
  self:SetWidgetLuaBindingValue("StarProgress1_Percent", StarProgressVal1)
  self:SetWidgetLuaBindingValue("StarProgress2_Percent", StarProgressVal2)
  self:SetWidgetLuaBindingValue("StarProgress3_Percent", StarProgressVal3)
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_StateSwitch_ActiveWidgetIndex", StarIconStateVal1)
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_StateSwitch_ActiveWidgetIndex", StarIconStateVal2)
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_StateSwitch_ActiveWidgetIndex", StarIconStateVal3)
end

return c_UMG_Horde_HUDIntegralTop
