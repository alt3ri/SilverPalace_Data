local c_UMG_TrainCarBattle_DeadEyeMask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_DeadEyeMask:OnInitialize()
  self.UISystem = self.ParentSubModule.SubSystems.TrainCarBattleUISystem
  self.OnDeadEyeChangedHandle = self.UISystem:RegisterOnDeadEyeChanged(self, self.OnDeadEyeChanged)
end

function c_UMG_TrainCarBattle_DeadEyeMask:OnUnInitialize()
  if self.OnDeadEyeChangedHandle then
    self.UISystem:UnRegisterOnDeadEyeChanged(self.OnDeadEyeChangedHandle)
    self.OnDeadEyeChangedHandle = nil
  end
end

function c_UMG_TrainCarBattle_DeadEyeMask:OnShow()
end

function c_UMG_TrainCarBattle_DeadEyeMask:OnHidden()
end

function c_UMG_TrainCarBattle_DeadEyeMask:OnDeadEyeChanged(bDeadEye)
end

return c_UMG_TrainCarBattle_DeadEyeMask
