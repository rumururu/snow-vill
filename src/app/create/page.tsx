import { CreateVillageForm } from "@/components/village/CreateVillageForm";

export const metadata = {
  alternates: { canonical: "/create/" },
  title: "새 마을 만들기 · New village — Snow Village",
};

/** S02 — create village. */
export default function CreatePage() {
  return <CreateVillageForm />;
}
