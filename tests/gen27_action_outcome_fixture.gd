extends StaticBody3D

var should_commit := false
var commit_count := 0
var resource_name := "fruit"

func can_interact(_actor: Node) -> bool:
	return true

func interact(actor: Node) -> bool:
	return _commit_resource(actor)

func collect_fresh_water(actor: Node) -> bool:
	return _commit_resource(actor)

func _commit_resource(actor: Node) -> bool:
	if not should_commit:
		return false
	var resources := actor.get_node_or_null("ActorResources")
	if resources == null or not bool(resources.call("add", resource_name, 1)):
		return false
	commit_count += 1
	return true
