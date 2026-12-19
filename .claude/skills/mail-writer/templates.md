# Mail Templates

Each template shows the short version. Change the wording to fit the tone, the audience and the user's style.
Use the same template for the Hindi mail. Leave out the `Subject:` line in a reply.
Drop any line that has no fact behind it, unless the reader needs that fact. Then use a placeholder.

1. [Bug or issue report](#1-bug-or-issue-report)
2. [CR status update](#2-cr-status-update)
3. [Deployment or release notice](#3-deployment-or-release-notice)
4. [Estimate or timeline](#4-estimate-or-timeline)
5. [Clarification request](#5-clarification-request)
6. [Delay or blocker](#6-delay-or-blocker)
7. [Follow-up or reminder](#7-follow-up-or-reminder)
8. [Meeting summary](#8-meeting-summary)

## 1. Bug or issue report

```text
Subject: [ID] <screen or feature>: <what goes wrong>

Hi <name>,

We found an issue in <feature> that affects <who>.

- What happens: <what the user sees>
- Expected: <what should happen>
- Status: <being checked / cause found / fixed>
- Workaround: <what users can do now>

<Ask, or when the next update will come.>
```

- **Detailed version adds:** steps to reproduce, environment, start time, cause, fix plan.
- **Watch out:** do not name a cause until it is confirmed. Do not blame a person or team.

## 2. CR status update

CR means Change Request: a request to change how the system works.

```text
Subject: CR-<number> <short title>: <status>

Hi <name>,

CR-<number> is <status>.

- Done: <finished work>
- In progress: <current work>
- Next: <next step and date>

<Ask, or "Nothing is needed from you right now.">
```

- **Detailed version adds:** item-by-item progress, risks, open questions, test status.
- **Watch out:** "developed", "tested" and "live" are different. Use the one the notes support.

## 3. Deployment or release notice

```text
Subject: <System> release on <date>, <time and time zone>

Hi <name>,

We will release <what> on <date> at <time and time zone>.

- What changes: <change the reader will notice>
- Impact: <downtime or no downtime>
- Contact: <who to reach if there is a problem>

<Ask, such as "Please save your work before <time>.">
```

- **Detailed version adds:** full change list, checks after release, rollback plan (how to go back to the old version).
- **Watch out:** never write "no downtime" unless the notes say so. For a finished release, write in the past tense.

## 4. Estimate or timeline

```text
Subject: Estimate for <work>: <total time>

Hi <name>,

The estimate for <work> is <total>.

- Includes: <what is covered>
- Does not include: <what is not covered>
- Depends on: <approval, data or access needed>

Please confirm by <date> so that we can start on <date>.
```

- **Detailed version adds:** time for each task, assumptions, risks.
- **Watch out:** keep effort (days of work) apart from the delivery date. Keep a range as a range.

## 5. Clarification request

```text
Subject: [ID] <n> question(s) on <topic>

Hi <name>,

I need your input on <topic> before I continue with <work>.

1. <Question one?>
2. <Question two?>

My suggestion is <option>, because <reason>.

Please reply by <date>, as <what is waiting>.
```

- **Detailed version adds:** current behaviour, an example for each question, effect of each option.
- **Watch out:** number the questions so the reader can answer by number. One question per line. Add a suggestion only if the notes have one.

## 6. Delay or blocker

```text
Subject: [ID] <work>: delayed to <new date>

Hi <name>,

<Work> will not be ready on <old date>. The new date is <new date>.

- Reason: <short, honest reason>
- Impact: <what this affects>
- What we are doing: <action>

<Ask, such as the help or decision you need.>
```

- **Detailed version adds:** what is already done, options to save time, next update time.
- **Watch out:** give the bad news in the first line. If there is no new date, say when you will share one. For a blocker, name exactly what will remove it.

## 7. Follow-up or reminder

```text
Subject: Reminder: <topic>, needed by <date>

Hi <name>,

I am following up on <request> from <date>.

- Pending: <what you still need>
- Why it matters: <what is waiting>

Could you please share it by <date>?
```

- **Detailed version adds:** short history of the request and the original question again.
- **Watch out:** stay polite. Do not write "as I already told you". For a second reminder, be shorter and clearer about the impact. If it is a reply in the same thread, leave out the subject line.

## 8. Meeting summary

```text
Subject: Summary: <meeting topic>, <date>

Hi all,

Here are the decisions and action items from <meeting>.

Decisions:
- <Decision>

Action items:
- <Owner>: <task>, by <date>

Open points:
- <Point that still needs an answer>

Please reply by <date> if I missed anything.
```

- **Detailed version adds:** key discussion points and the people who joined.
- **Watch out:** every action item needs an owner and a date. If one is missing, use `[owner]` or `[date]`. Do not turn a discussion into a decision.
