extends StaticBody3D

var should_commit := false
var commit_count := 0

func can_interact(_actor: Node) -> bool:
	return true

func interact(actor: Node) -> bool:
	if not should_commit:
		return false
	var resources := actor.get_node_or_null("ActorResources")
	if resources == null or not bool(resources.call("add", "fruit", 1)):
		return false
	commit_count += 1
	return true
