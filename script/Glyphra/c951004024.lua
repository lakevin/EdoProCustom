--Glyphra Vesper
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,1)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN,s.target,s.operation,true)
	Glyphra.AddMaterialPlacement(c,id)
end
s.listed_series={Glyphra.SET}
s.listed_names={Glyphra.TOKEN}
function s.filter(c)
	return c:IsSetCard(Glyphra.SET) and c:IsSpellTrap() and c:IsAbleToGrave()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Glyphra.CanSummonFragmentToken(tp) and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.operation(e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
  Glyphra.SummonFragmentToken(e,tp,POS_FACEUP_DEFENSE)
 end
end
