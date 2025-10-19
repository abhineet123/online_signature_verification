function fired_rules=getFiredRules(input,rules_parametrs)
% tests the given input against each of the rules and returns the rule ids
% as well as the corresponding membership values of rules that produce
% non-zero value.

no_of_rules=size(rules_parametrs,1);
fired_rule_count=0;
for rule_id=1:no_of_rules
    a=rules_parametrs(rule_id,1);
    b=rules_parametrs(rule_id,2);
    c=rules_parametrs(rule_id,3);
    membership_value=getTriangularMembershipValue( input,a,b,c );
    if(membership_value>0)
        fired_rule_count=fired_rule_count+1;
        fired_rules(fired_rule_count,1)=rule_id;
        fired_rules(fired_rule_count,2)=membership_value;
    end
end

end

