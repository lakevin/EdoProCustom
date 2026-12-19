--Glyphra Borealis
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
 Glyphra.AddLinkProcedure(c,1)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,{id,0})
 e:SetCondition(function(e) return e:GetHandler():IsLocation(LOCATION_EMZONE) end)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
s.listed_series={Glyphra.SET}
function s.zones(c,source,tp)
 local zone=0
 local column=source:GetSequence()
 local linked=source:GetLinkedZone(tp)&ZONES_MMZ
 local arrows=c:LinkMarker()
 for seq=0,4 do
  local marker=seq==column-1 and LINK_MARKER_BOTTOM_RIGHT
   or seq==column and LINK_MARKER_BOTTOM
   or seq==column+1 and LINK_MARKER_BOTTOM_LEFT or 0
  if linked&(1<<seq)~=0 and arrows&marker~=0 then zone=zone|(1<<seq) end
 end
 return zone
end
function s.spfilter(c,e,tp,source)
 local zone=s.zones(c,source,tp)
 return c:IsSetCard(Glyphra.SET) and c:IsLinkMonster() and c:Level()==1 and zone~=0
  and Duel.GetLocationCountFromEx(tp,tp,nil,c,zone)>0
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_LINK,tp,false,false,POS_FACEUP,tp,zone)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Glyphra.CanPlace(e:GetHandler()) end
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsControler(tp) or not c:IsFaceup() or not c:IsLocation(LOCATION_EMZONE) then return end
 if not Glyphra.PlaceAsSpell(c,e,tp) then return end
 if not Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
  or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c):GetFirst()
 if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_LINK,tp,tp,false,false,POS_FACEUP,s.zones(sc,c,tp))>0 then sc:CompleteProcedure() end
end
