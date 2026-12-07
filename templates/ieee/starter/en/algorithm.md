Nodes update their cost every round and advertise it to their neighbours:

```python caption="Relay selection at each node"
def next_hop(node):
    return min(node.neighbours, key=lambda n: n.cost + n.distance_to_sink)
```
