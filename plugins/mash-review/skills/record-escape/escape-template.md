---
date: <YYYY-MM-DD, today>
topic: <lowercase words joined by -, the subject: angular-subscriptions, discount-tax>
source: <link to the review comment, issue or pull request; leave this line out when there is none>
standard: <the name of the project review standard skill that covers it, or none>
confirmed: <yes when a reviewer said escape: yes or a user said a review passed this code; else no>
---

<One paragraph on one line, in ASD-STE100: the conditions, then the incorrect result, then the expected result.>

<!--
File name: <date>-<slug>.md in <main worktree>/.mash-review/escapes/, where the slug is lowercase words joined by -, at most 60 characters. When the name exists, here or in processed/, add -2, -3 and so on before .md. Delete this comment.

Example:

---
date: 2026-11-23
topic: angular-subscriptions
source: https://github.com/acme/shop/pull/12#discussion_r222
standard: none
confirmed: yes
---

When a component subscribes to a store selector in ngOnInit, the subscription stays after the component is destroyed. The component must unsubscribe when it is destroyed.
-->
